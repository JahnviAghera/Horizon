-- ============================================================================
-- Horizon Production Database Schema (Supabase / PostgreSQL 15+)
-- Project Ref: wyuyhcuucslruazybahj
--
-- Security & Performance Conventions:
--   1. Every exposed table in `public` enables AND forces Row Level Security.
--   2. Policies specify `TO authenticated` and wrap `auth.uid()` in `(select auth.uid())`
--      so Postgres caches the caller UID per statement rather than per row.
--   3. UPDATE policies enforce both `USING` and `WITH CHECK` ownership checks.
--   4. All user-scoped tables include B-tree indexes on `user_id` and sort keys.
--   5. Triggers/RPCs default to `SECURITY INVOKER` with `SET search_path = ''`.
-- ============================================================================

create extension if not exists pgcrypto;

-- Private schema for internal trigger/helper functions (not exposed by Data API).
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- Automatically keeps `updated_at` current on row modifications.
create or replace function private.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = timezone('utc', now());
  return new;
end;
$$;

-- ============================================================================
-- 1. PROFILES
-- ============================================================================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  goals text[] not null default '{}',
  preferred_window text not null default 'Morning'
    check (preferred_window in ('Morning', 'Afternoon', 'Night')),
  daily_goal_minutes smallint not null default 5
    check (daily_goal_minutes between 1 and 60),
  notifications_enabled boolean not null default false,
  health_sync_enabled boolean not null default false,
  app_icon text not null default 'Portal',
  theme_mode text not null default 'night'
    check (theme_mode in ('night', 'moss', 'black')),
  soundscape text not null default 'River',
  inhale_exhale_tone text not null default 'Sine',
  vibration_enabled boolean not null default true,
  voice_guide text not null default 'Lexi',
  subscription_tier text not null default 'free'
    check (subscription_tier in ('free', 'trial', 'annual', 'monthly')),
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

alter table public.profiles enable row level security;
alter table public.profiles force row level security;

create policy "profiles_select_own"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "profiles_insert_own"
  on public.profiles for insert
  to authenticated
  with check ((select auth.uid()) = id);

create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "profiles_delete_own"
  on public.profiles for delete
  to authenticated
  using ((select auth.uid()) = id);

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- Automatically provisions a `public.profiles` row when a user signs up.
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke execute on function private.handle_new_user() from public, anon, authenticated, service_role;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- ============================================================================
-- 2. LUNG TESTS
-- ============================================================================
create table if not exists public.lung_tests (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  exhale_seconds numeric(5, 1) not null
    check (exhale_seconds > 0 and exhale_seconds <= 180),
  lung_score smallint not null
    check (lung_score between 0 and 100),
  opted_out boolean not null default false,
  recorded_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_lung_tests_user_recorded
  on public.lung_tests (user_id, recorded_at desc);

alter table public.lung_tests enable row level security;
alter table public.lung_tests force row level security;

create policy "lung_tests_select_own"
  on public.lung_tests for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "lung_tests_insert_own"
  on public.lung_tests for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "lung_tests_delete_own"
  on public.lung_tests for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- ============================================================================
-- 3. BREATHING SESSIONS
-- ============================================================================
create table if not exists public.breathing_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  exercise_title text not null,
  session_type text not null default 'timed'
    check (session_type in ('timed', 'guided_class', 'sleep_timer')),
  duration_seconds integer not null check (duration_seconds > 0),
  breaths_count integer not null check (breaths_count >= 0),
  inhale_seconds smallint not null default 4 check (inhale_seconds between 1 and 30),
  exhale_seconds smallint not null default 6 check (exhale_seconds between 1 and 30),
  completed_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_breathing_sessions_user_completed
  on public.breathing_sessions (user_id, completed_at desc);

alter table public.breathing_sessions enable row level security;
alter table public.breathing_sessions force row level security;

create policy "breathing_sessions_select_own"
  on public.breathing_sessions for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "breathing_sessions_insert_own"
  on public.breathing_sessions for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "breathing_sessions_delete_own"
  on public.breathing_sessions for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- ============================================================================
-- 4. FAVORITES
-- ============================================================================
create table if not exists public.favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  item_kind text not null check (item_kind in ('exercise', 'guided_class')),
  item_title text not null,
  created_at timestamptz not null default timezone('utc', now()),
  unique (user_id, item_kind, item_title)
);

create index if not exists idx_favorites_user_kind
  on public.favorites (user_id, item_kind);

alter table public.favorites enable row level security;
alter table public.favorites force row level security;

create policy "favorites_select_own"
  on public.favorites for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "favorites_insert_own"
  on public.favorites for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "favorites_delete_own"
  on public.favorites for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- ============================================================================
-- 5. REMINDERS
-- ============================================================================
create table if not exists public.reminders (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  label text not null check (label in ('Morning', 'Afternoon', 'Night')),
  time_of_day time not null,
  frequency text not null default 'Everyday',
  is_automatic boolean not null default true,
  enabled boolean not null default true,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_reminders_user
  on public.reminders (user_id);

alter table public.reminders enable row level security;
alter table public.reminders force row level security;

create policy "reminders_select_own"
  on public.reminders for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "reminders_insert_own"
  on public.reminders for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "reminders_update_own"
  on public.reminders for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "reminders_delete_own"
  on public.reminders for delete
  to authenticated
  using ((select auth.uid()) = user_id);

drop trigger if exists trg_reminders_updated_at on public.reminders;
create trigger trg_reminders_updated_at
  before update on public.reminders
  for each row execute function private.set_updated_at();

-- ============================================================================
-- 6. AGGREGATE PROGRESS & ACCOUNT DATA CLEANUP RPCs (SECURITY INVOKER)
-- ============================================================================
create or replace function public.get_user_progress_summary()
returns jsonb
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_total_sessions integer := 0;
  v_total_breaths integer := 0;
  v_total_minutes integer := 0;
  v_today_minutes integer := 0;
  v_latest_score integer := null;
  v_latest_exhale numeric := null;
  v_session_dates date[] := '{}';
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  select
    count(*)::integer,
    coalesce(sum(breaths_count), 0)::integer,
    coalesce(round(sum(duration_seconds) / 60.0), 0)::integer,
    coalesce(
      round(sum(duration_seconds) filter (where completed_at::date = current_date) / 60.0),
      0
    )::integer,
    coalesce(array_agg(distinct completed_at::date order by completed_at::date desc), '{}')
  into
    v_total_sessions,
    v_total_breaths,
    v_total_minutes,
    v_today_minutes,
    v_session_dates
  from public.breathing_sessions
  where user_id = v_uid;

  select lung_score, exhale_seconds
  into v_latest_score, v_latest_exhale
  from public.lung_tests
  where user_id = v_uid
  order by recorded_at desc
  limit 1;

  return jsonb_build_object(
    'total_sessions', v_total_sessions,
    'total_breaths', v_total_breaths,
    'total_minutes', v_total_minutes,
    'today_minutes', v_today_minutes,
    'latest_lung_score', v_latest_score,
    'latest_exhale_seconds', v_latest_exhale,
    'session_dates', v_session_dates
  );
end;
$$;

grant execute on function public.get_user_progress_summary() to authenticated;

create or replace function public.delete_my_account_data()
returns void
language plpgsql
security invoker
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  delete from public.reminders where user_id = v_uid;
  delete from public.favorites where user_id = v_uid;
  delete from public.breathing_sessions where user_id = v_uid;
  delete from public.lung_tests where user_id = v_uid;
  delete from public.profiles where id = v_uid;
end;
$$;

grant execute on function public.delete_my_account_data() to authenticated;
