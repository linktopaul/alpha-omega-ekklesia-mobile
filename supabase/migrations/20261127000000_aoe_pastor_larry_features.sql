-- =============================================================================
-- Alpha Omega Ekklesia Mobile — Pastor Larry Joshua Augustus Beta Feedback Migration
-- 1. Pastoral Calendar Mapping (Birthdays, Anniversaries, Baptisms & Prayer Follow-Ups)
-- 2. Interactive Testimonies, Activity Pages (Pics + Short Write-Up) & Short Reels
-- =============================================================================

create table if not exists public.aoe_pastor_calendar_events (
  id text primary key,
  source_type text not null check (source_type in ('birthday', 'anniversary', 'baptism', 'prayer_request')),
  source_id text not null,
  event_title text not null,
  family_id text not null,
  scheduled_time_ist text not null default '08:30 AM IST',
  pastor_assignee text not null default 'Pastor Larry Joshua Augustus & Pastor Soma Augustus',
  calendar_synced boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.aoe_community_posts (
  id text primary key,
  post_type text not null check (post_type in ('testimony', 'activity', 'reel')),
  title text not null,
  short_write_up text not null,
  author_name text not null,
  author_role text not null,
  family_id text not null,
  ministry_tag text not null,
  media_captions jsonb not null default '[]'::jsonb,
  reel_duration text,
  scripture_ref text,
  amen_count int not null default 0,
  praise_count int not null default 0,
  comments jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default now()
);

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('aoe-community-media', 'aoe-community-media', true, 52428800, array['image/png', 'image/jpeg', 'image/webp', 'video/mp4', 'video/quicktime'])
on conflict (id) do nothing;

alter table public.aoe_pastor_calendar_events enable row level security;
alter table public.aoe_community_posts enable row level security;

create policy "Beta read/write aoe_pastor_calendar_events" on public.aoe_pastor_calendar_events for all using (true) with check (true);
create policy "Beta read/write aoe_community_posts" on public.aoe_community_posts for all using (true) with check (true);
create policy "Beta storage read/write aoe-community-media" on storage.objects for all using (bucket_id = 'aoe-community-media') with check (bucket_id = 'aoe-community-media');
