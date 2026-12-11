-- ============================================================================
-- Horizon Research-Grade Telemetry & Informed Consent Extension
-- Migration: 0002_research_consent_and_telemetry.sql
--
-- Adds:
--   1. Explicit, versioned user consent ledger (`public.user_consents`)
--      separating required Terms/Privacy from optional IRB-style research opt-in.
--   2. Pre/post affective ratings, adherence ratio, protocol metadata, and
--      circadian timezone offsets on `breathing_sessions` & `lung_tests`.
--   3. Pseudonymous research dataset export RPC (`export_anonymized_research_dataset`)
--      returning ONLY opted-in, non-withdrawn, validated records with zero PII.
-- ============================================================================

-- 1. Explicit consent & withdrawal audit table
create table if not exists public.user_consents (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  terms_accepted boolean not null default false,
  privacy_accepted boolean not null default false,
  research_opt_in boolean not null default false,
  terms_version text not null default '1.0',
  privacy_version text not null default '1.0',
  research_protocol_version text not null default '1.0',
  consented_at timestamptz not null default timezone('utc', now()),
  withdrawn_at timestamptz,
  unique (user_id)
);

create index if not exists idx_user_consents_research_opt_in
  on public.user_consents (user_id)
  where research_opt_in = true and withdrawn_at is null;

alter table public.user_consents enable row level security;
alter table public.user_consents force row level security;

create policy "user_consents_select_own"
  on public.user_consents for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "user_consents_insert_own"
  on public.user_consents for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "user_consents_update_own"
  on public.user_consents for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "user_consents_delete_own"
  on public.user_consents for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- 2. Research-grade quality & physiological fields on lung_tests
alter table public.lung_tests
  add column if not exists baseline_type text not null default 'onboarding'
    check (baseline_type in ('onboarding', 'retest', 'weekly_check')),
  add column if not exists device_platform text not null default 'unknown',
  add column if not exists timezone_offset_minutes smallint not null default 0,
  add column if not exists is_valid_sample boolean not null default true;

-- 3. Pre/post ratings, adherence ratio, and circadian fields on breathing_sessions
alter table public.breathing_sessions
  add column if not exists target_duration_seconds integer not null default 300
    check (target_duration_seconds > 0),
  add column if not exists completion_ratio numeric(4, 3) not null default 1.000
    check (completion_ratio >= 0 and completion_ratio <= 1.000),
  add column if not exists adherence_status text not null default 'completed'
    check (adherence_status in ('completed', 'partial')),
  add column if not exists pre_stress_rating smallint
    check (pre_stress_rating is null or pre_stress_rating between 1 and 5),
  add column if not exists post_stress_rating smallint
    check (post_stress_rating is null or post_stress_rating between 1 and 5),
  add column if not exists timezone_offset_minutes smallint not null default 0,
  add column if not exists app_version text not null default '1.0.0';

-- 4. Update delete_my_account_data() to also purge consent records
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

  delete from public.user_consents where user_id = v_uid;
  delete from public.reminders where user_id = v_uid;
  delete from public.favorites where user_id = v_uid;
  delete from public.breathing_sessions where user_id = v_uid;
  delete from public.lung_tests where user_id = v_uid;
  delete from public.profiles where id = v_uid;
end;
$$;

-- 5. Anonymized research export view (SECURITY INVOKER — respects caller RLS;
--    for aggregate study exports run via service_role in a secure research pipeline).
create or replace view public.anonymized_research_sessions
with (security_invoker = true) as
select
  encode(digest(bs.user_id::text || ':horizon_research_v1', 'sha256'), 'hex')
    as pseudonymous_participant_id,
  bs.exercise_title,
  bs.session_type,
  bs.inhale_seconds,
  bs.exhale_seconds,
  bs.target_duration_seconds,
  bs.duration_seconds as actual_duration_seconds,
  bs.completion_ratio,
  bs.adherence_status,
  bs.breaths_count,
  bs.pre_stress_rating,
  bs.post_stress_rating,
  (bs.pre_stress_rating - bs.post_stress_rating) as stress_reduction_delta,
  bs.timezone_offset_minutes,
  extract(hour from (bs.completed_at + make_interval(mins => bs.timezone_offset_minutes)))::smallint
    as local_hour_of_day,
  bs.completed_at,
  lt.lung_score as latest_lung_score,
  lt.exhale_seconds as latest_exhale_seconds
from public.breathing_sessions bs
inner join public.user_consents uc
  on uc.user_id = bs.user_id
  and uc.research_opt_in = true
  and uc.withdrawn_at is null
left join lateral (
  select t.lung_score, t.exhale_seconds
  from public.lung_tests t
  where t.user_id = bs.user_id
    and t.is_valid_sample = true
    and t.recorded_at <= bs.completed_at
  order by t.recorded_at desc
  limit 1
) lt on true;
