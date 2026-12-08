import json
import os
import subprocess
import urllib.request
import urllib.error


SUPABASE_URL = os.environ["SUPABASE_URL"].rstrip("/")
SUPABASE_KEY = os.environ["SUPABASE_ANON_KEY"]
REPO = os.environ["REPO"]


def supabase_request(method: str, path: str, body=None):
    url = f"{SUPABASE_URL}/rest/v1/{path}"
    headers = {
        "apikey": SUPABASE_KEY,
        "Authorization": f"Bearer {SUPABASE_KEY}",
        "Content-Type": "application/json",
        "Accept": "application/json",
    }
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=20) as resp:
        raw = resp.read().decode("utf-8").strip()
        return json.loads(raw) if raw else None


def ensure_label(name: str, color: str, desc: str):
    subprocess.run(
        ["gh", "label", "create", name, "--repo", REPO, "--color", color, "--description", desc, "--force"],
        check=False,
        capture_output=True,
        text=True,
    )


def main():
    # Fetch all items approved by Owner/Pastor that do NOT yet have a real GitHub Issue number
    rows = supabase_request(
        "GET",
        "aoe_beta_feedback_queue?status=eq.APPROVED_GITHUB&github_issue_number=is.null&select=*&order=submitted_at.asc",
    )
    if not rows:
        print("No newly approved Beta AI items awaiting GitHub Issue creation.")
        return

    ensure_label("antigravity-auto", "18284A", "Assigned to Antigravity Autonomous Cloud Coder")
    ensure_label("beta-feedback", "BA9A45", "Approved from Alpha Omega Ekklesia Beta AI Queue")

    for row in rows:
        item_id = row["id"]
        title = row.get("issue_title") or f"Beta Feedback {item_id}"
        category = row.get("issue_category") or "enhancement"
        priority = row.get("priority") or "P1"
        target_file = row.get("target_file") or "lib/screens/aoe_home_screen.dart"
        criteria = row.get("acceptance_criteria") or []
        criteria_md = "\n".join(f"- [ ] {c}" for c in criteria) if criteria else "- [ ] Implement requested enhancement cleanly."

        body = f"""### AI Multimodal Beta Feedback (`{item_id}` · Approved by Owner)

- **Reported By**: {row.get('submitter_name', 'Beta Tester')} (`{row.get('submitter_role', 'MEMBER')}` · `{row.get('family_id', '')}`)
- **Module**: {row.get('module_name', 'App')}
- **Target File**: `{target_file}`
- **Priority**: `{priority}` · **Category**: `{category}`
- **Voice Note (`{row.get('voice_duration', '00:20')}`)**: {row.get('voice_storage_url') or row.get('voice_file_name')}
  > {row.get('voice_transcript', '')}
- **Screenshot Visual Inspection (`Gemini Vision`)**: {row.get('screenshot_storage_url') or row.get('screenshot_file_name')}
  > {row.get('screenshot_visual_analysis', '')}

#### Acceptance Criteria
{criteria_md}
"""
        ensure_label(category, "0284C7", f"Issue category: {category}")

        proc = subprocess.run(
            [
                "gh", "issue", "create",
                "--repo", REPO,
                "--title", title,
                "--body", body,
                "--label", f"{category},beta-feedback,antigravity-auto",
            ],
            check=True,
            capture_output=True,
            text=True,
        )
        issue_url = proc.stdout.strip().splitlines()[-1].strip()
        issue_num = int(issue_url.rstrip("/").split("/")[-1])
        print(f"Created real GitHub Issue #{issue_num} for {item_id}: {issue_url}")

        # Write real GitHub Issue # and URL back to Supabase
        supabase_request(
            "PATCH",
            f"aoe_beta_feedback_queue?id=eq.{item_id}",
            {
                "github_issue_number": issue_num,
                "github_issue_url": issue_url,
            },
        )

        # Immediately dispatch Stage 2: Antigravity Autonomous Cloud Coder
        subprocess.run(
            [
                "gh", "workflow", "run", "2-antigravity-cloud-coder.yml",
                "--repo", REPO,
                "-f", f"issue_number={issue_num}",
            ],
            check=True,
        )
        print(f"Dispatched 2-antigravity-cloud-coder.yml for Issue #{issue_num}")


if __name__ == "__main__":
    main()
