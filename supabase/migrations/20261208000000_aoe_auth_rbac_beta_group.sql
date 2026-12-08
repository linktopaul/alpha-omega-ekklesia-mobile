-- =============================================================================
-- Alpha Omega Ekklesia Mobile — Option A Auth (Mobile + 6-Digit PIN + Biometric)
-- Role-Based Access Control (APP_OWNER, SUPER_BOSS, GROUP_ADMIN, MEMBER)
-- + Dedicated "8. Beta Testers" Group (AOE-GRP-08) with Pastoral Promotion Flow
-- =============================================================================

create extension if not exists "pgcrypto";

-- -----------------------------------------------------------------------------
-- 1. USER PROFILES & ROLE-BASED ACCESS TABLE (aoe_user_profiles)
-- -----------------------------------------------------------------------------
create table if not exists public.aoe_user_profiles (
  phone text primary key,                    -- 10-digit normalized Indian mobile e.g. '9840011223'
  pin_hash text not null,                    -- SHA-256('aoe_chennai_2026:' || phone || ':' || 6-digit-pin)
  full_name text not null,
  family_name text not null,
  locality text not null default 'Chennai',
  family_id text,                            -- e.g. 'AOE-FAM-2026-001' (NULL until approved)
  member_sub_id text,                        -- e.g. 'AOE-FAM-2026-001-H1'
  role text not null default 'MEMBER'
    check (role in ('APP_OWNER', 'SUPER_BOSS', 'GROUP_ADMIN', 'MEMBER')),
  approval_status text not null default 'PENDING_APPROVAL'
    check (approval_status in ('PENDING_APPROVAL', 'APPROVED', 'SUSPENDED')),
  is_beta_tester boolean not null default false,
  managed_group_ids jsonb not null default '[]'::jsonb,
  joined_group_ids jsonb not null default '[]'::jsonb,
  approved_by text,
  biometric_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.aoe_user_profiles enable row level security;

drop policy if exists "Beta read/write aoe_user_profiles" on public.aoe_user_profiles;
create policy "Beta read/write aoe_user_profiles"
  on public.aoe_user_profiles for all
  using (true) with check (true);

-- -----------------------------------------------------------------------------
-- 2. ADD GROUP #8: "Beta Testers" (AOE-GRP-08)
-- -----------------------------------------------------------------------------
insert into public.aoe_fellowship_groups (
  group_id, group_number, name, schedule, venue, admin_name, admin_member_id
) values (
  'AOE-GRP-08',
  8,
  'Beta Testers',
  'Active Beta Testing · Daily Feedback',
  'Alpha Omega Ekklesia Digital Lab',
  'Paul (App Owner) · Pastors Assign Admins',
  'AOE-OWNER-001'
) on conflict (group_id) do nothing;

-- -----------------------------------------------------------------------------
-- 3. SEED CORE ACCOUNTS (App Owner, Super Boss Pastors, Group Admin, Beta Tester)
-- -----------------------------------------------------------------------------
insert into public.aoe_user_profiles (
  phone, pin_hash, full_name, family_name, locality, family_id, member_sub_id,
  role, approval_status, is_beta_tester, managed_group_ids, joined_group_ids, approved_by
) values
(
  '9900000001',
  encode(digest('aoe_chennai_2026:9900000001:123456', 'sha256'), 'hex'),
  'Paul (App Owner)',
  'App Administration',
  'Chennai',
  'AOE-OWNER-001',
  'AOE-OWNER-001',
  'APP_OWNER',
  'APPROVED',
  true,
  '["AOE-GRP-08"]'::jsonb,
  '["AOE-GRP-01","AOE-GRP-02","AOE-GRP-03","AOE-GRP-04","AOE-GRP-05","AOE-GRP-06","AOE-GRP-07","AOE-GRP-08"]'::jsonb,
  'System Founder'
),
(
  '9840011223',
  encode(digest('aoe_chennai_2026:9840011223:112233', 'sha256'), 'hex'),
  'Pastor Larry Joshua Augustus',
  'The Augustus Family',
  'Kilpauk, Chennai',
  'AOE-FAM-2026-001',
  'AOE-FAM-2026-001-H1',
  'SUPER_BOSS',
  'APPROVED',
  true,
  '["AOE-GRP-01","AOE-GRP-02","AOE-GRP-03","AOE-GRP-04","AOE-GRP-05","AOE-GRP-06","AOE-GRP-07","AOE-GRP-08"]'::jsonb,
  '["AOE-GRP-01","AOE-GRP-02","AOE-GRP-03","AOE-GRP-04","AOE-GRP-05","AOE-GRP-06","AOE-GRP-07","AOE-GRP-08"]'::jsonb,
  'Founding Senior Pastor'
),
(
  '9840011224',
  encode(digest('aoe_chennai_2026:9840011224:112244', 'sha256'), 'hex'),
  'Pastor Soma Augustus',
  'The Augustus Family',
  'Kilpauk, Chennai',
  'AOE-FAM-2026-001',
  'AOE-FAM-2026-001-S1',
  'SUPER_BOSS',
  'APPROVED',
  true,
  '["AOE-GRP-01","AOE-GRP-02","AOE-GRP-03","AOE-GRP-04","AOE-GRP-05","AOE-GRP-06","AOE-GRP-07","AOE-GRP-08"]'::jsonb,
  '["AOE-GRP-01","AOE-GRP-02","AOE-GRP-03","AOE-GRP-04","AOE-GRP-05","AOE-GRP-06","AOE-GRP-07","AOE-GRP-08"]'::jsonb,
  'Founding Co-Pastor'
),
(
  '9841244510',
  encode(digest('aoe_chennai_2026:9841244510:223344', 'sha256'), 'hex'),
  'Desmond Fernandez',
  'The Fernandez Family',
  'Perambur, Chennai',
  'AOE-FAM-2026-002',
  'AOE-FAM-2026-002-H1',
  'GROUP_ADMIN',
  'APPROVED',
  false,
  '["AOE-GRP-02"]'::jsonb,
  '["AOE-GRP-01","AOE-GRP-02"]'::jsonb,
  'Pastor Larry Joshua Augustus'
),
(
  '9841244512',
  encode(digest('aoe_chennai_2026:9841244512:334455', 'sha256'), 'hex'),
  'Aaron Fernandez',
  'The Fernandez Family',
  'Perambur, Chennai',
  'AOE-FAM-2026-002',
  'AOE-FAM-2026-002-C1',
  'MEMBER',
  'APPROVED',
  true,
  '[]'::jsonb,
  '["AOE-GRP-05","AOE-GRP-08"]'::jsonb,
  'Pastor Larry Joshua Augustus'
),
(
  '9840555001',
  encode(digest('aoe_chennai_2026:9840555001:445566', 'sha256'), 'hex'),
  'Trevor D''Monte',
  'The D''Monte Family',
  'Vepery, Chennai',
  'AOE-FAM-2026-005',
  'AOE-FAM-2026-005-H1',
  'MEMBER',
  'APPROVED',
  true,
  '[]'::jsonb,
  '["AOE-GRP-06","AOE-GRP-08"]'::jsonb,
  'Pastor Soma Augustus'
)
on conflict (phone) do nothing;
