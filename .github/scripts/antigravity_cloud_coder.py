import json
import os
import re
import subprocess
import sys
import urllib.request
import urllib.error


REPO = os.environ["REPO"]
ISSUE_NUMBER = os.environ["ISSUE_NUMBER"]
GEMINI_API_KEY = os.environ.get("GEMINI_API_KEY", "").strip()


def run(cmd, check=True):
    print(f"$ {' '.join(cmd)}")
    return subprocess.run(cmd, check=check, capture_output=True, text=True)


def comment_issue(message: str):
    run(["gh", "issue", "comment", ISSUE_NUMBER, "--repo", REPO, "--body", message], check=False)


def call_gemini(prompt: str) -> dict:
    model = "gemini-2.5-flash"
    url = f"https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent?key={GEMINI_API_KEY}"
    payload = {
        "contents": [{"parts": [{"text": prompt}]}],
        "generationConfig": {
            "responseMimeType": "application/json",
            "temperature": 0.2,
        },
    }
    req = urllib.request.Request(
        url,
        data=json.dumps(payload).encode("utf-8"),
        headers={"Content-Type": "application/json"},
        method="POST",
    )
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    text = data["candidates"][0]["content"]["parts"][0]["text"]
    return json.loads(text)


def extract_target_file(body: str) -> str:
    match = re.search(r"Target (?:File|Module)\*\*:\s*`([^`]+)`", body)
    if match and os.path.exists(match.group(1)):
        return match.group(1)
    return "lib/screens/aoe_home_screen.dart"


def main():
    issue_proc = run(["gh", "issue", "view", ISSUE_NUMBER, "--repo", REPO, "--json", "number,title,body,state"])
    issue = json.loads(issue_proc.stdout)

    if issue["state"] != "OPEN":
        print(f"Issue #{ISSUE_NUMBER} is already {issue['state']}; skipping.")
        return

    if not GEMINI_API_KEY:
        comment_issue(
            "### Antigravity Cloud Coder — Setup Required\n\n"
            "This issue was automatically assigned to **Antigravity Cloud Coder**, but the repository secret **`GEMINI_API_KEY`** is not configured yet.\n\n"
            "Add your free Gemini API key in **GitHub Repo → Settings → Secrets and variables → Actions → New repository secret (`GEMINI_API_KEY`)**, then re-run this workflow!"
        )
        print("GEMINI_API_KEY secret missing; posted guidance on issue.")
        sys.exit(1)

    target_file = extract_target_file(issue["body"] or "")
    target_content = ""
    if os.path.exists(target_file):
        with open(target_file, "r", encoding="utf-8") as f:
            target_content = f.read()

    test_content = ""
    if os.path.exists("test/widget_test.dart"):
        with open("test/widget_test.dart", "r", encoding="utf-8") as f:
            test_content = f.read()

    comment_issue(
        f"🤖 **Antigravity Cloud Coder** picked up Issue `#{ISSUE_NUMBER}` (`{target_file}`) on GitHub Actions Linux runner. Implementing & verifying tests now..."
    )

    last_error = ""
    plan = None
    for attempt in range(1, 3):
        prompt = f"""You are Antigravity, an expert Flutter/Dart engineer working on Alpha Omega Ekklesia Mobile.
Implement GitHub Issue #{ISSUE_NUMBER} cleanly with zero compile errors, zero warnings, and passing widget tests.

ISSUE TITLE:
{issue['title']}

ISSUE DESCRIPTION:
{issue['body']}

TARGET FILE ({target_file}):
```dart
{target_content}
```

EXISTING WIDGET TESTS (test/widget_test.dart):
```dart
{test_content}
```

{f'PREVIOUS ATTEMPT FAILED WITH THIS ERROR — FIX IT COMPLETELY:{chr(10)}{last_error}' if last_error else ''}

Return ONLY valid JSON with this exact schema:
{{
  "commit_message": "feat(...): concise summary",
  "pr_summary": "Markdown bullet summary of changes made",
  "files": [
    {{
      "path": "{target_file}",
      "content": "COMPLETE updated Dart file contents"
    }}
  ]
}}
Rules:
- Preserve all existing widget keys, class names, constructors, and behavior tested by test/widget_test.dart.
- Only modify files inside lib/ or test/.
- Return complete valid Dart file contents (never partial diffs or ellipses).
"""
        plan = call_gemini(prompt)
        for file_entry in plan.get("files", []):
            path = file_entry["path"].lstrip("/")
            if not (path.startswith("lib/") or path.startswith("test/")):
                continue
            os.makedirs(os.path.dirname(path), exist_ok=True)
            with open(path, "w", encoding="utf-8") as f:
                f.write(file_entry["content"])

        analyze = run(["flutter", "analyze", "--no-fatal-infos"], check=False)
        test = run(["flutter", "test", "test/widget_test.dart"], check=False)
        if analyze.returncode == 0 and test.returncode == 0:
            print(f"Attempt {attempt} passed flutter analyze & flutter test!")
            last_error = ""
            break
        last_error = f"ANALYZE ({analyze.returncode}):\n{analyze.stdout}\n{analyze.stderr}\n\nTEST ({test.returncode}):\n{test.stdout}\n{test.stderr}"
        print(f"Attempt {attempt} failed:\n{last_error}")

    if last_error:
        comment_issue(
            f"❌ **Antigravity Cloud Coder** could not pass automated Flutter verification after 2 attempts:\n```\n{last_error[:2500]}\n```"
        )
        sys.exit(1)

    branch = f"antigravity/issue-{ISSUE_NUMBER}"
    run(["git", "config", "user.name", "Antigravity Cloud Coder"])
    run(["git", "config", "user.email", "antigravity-bot@aoekklesia.org"])
    run(["git", "checkout", "-B", branch])
    run(["git", "add", "lib/", "test/"])

    diff_check = run(["git", "diff", "--cached", "--quiet"], check=False)
    if diff_check.returncode == 0:
        comment_issue("No code changes were necessary for this issue.")
        return

    commit_msg = (plan.get("commit_message") or f"feat: resolve issue #{ISSUE_NUMBER}").splitlines()[0]
    run(["git", "commit", "-m", f"{commit_msg} (Closes #{ISSUE_NUMBER})"])
    run(["git", "push", "-f", "origin", branch])

    pr_body = f"""## Autonomous Implementation for Issue #{ISSUE_NUMBER}

{plan.get('pr_summary', '')}

Closes #{ISSUE_NUMBER}

---
- Verified locally in Cloud CI with `flutter analyze --no-fatal-infos` and `flutter test test/widget_test.dart`.
- Triggering **Automatic Code Review & Auto-Merge** workflow next.
"""
    pr_proc = run(
        [
            "gh", "pr", "create",
            "--repo", REPO,
            "--base", "main",
            "--head", branch,
            "--title", f"{commit_msg} (#{ISSUE_NUMBER})",
            "--body", pr_body,
        ]
    )
    pr_url = pr_proc.stdout.strip().splitlines()[-1].strip()
    pr_number = pr_url.rstrip("/").split("/")[-1]
    print(f"Opened Pull Request #{pr_number}: {pr_url}")

    comment_issue(f"✅ **Antigravity Cloud Coder** opened Pull Request **#{pr_number}**: {pr_url}\nHanding off to **Automatic Code Review & Release**...")

    # Explicitly dispatch Stage 3 (Auto Code Review & Auto-Merge)
    run(
        [
            "gh", "workflow", "run", "3-auto-code-review-and-merge.yml",
            "--repo", REPO,
            "-f", f"pr_number={pr_number}",
        ],
        check=True,
    )


if __name__ == "__main__":
    main()
