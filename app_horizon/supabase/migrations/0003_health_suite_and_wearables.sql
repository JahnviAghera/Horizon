-- ============================================================================
-- Horizon Multi-App Health Suite & Wearable Biometric Integration
-- Migration: 0003_health_suite_and_wearables.sql
--
-- Connects Horizon Breathwork with companion health apps (e.g. Horizon Run)
-- under one `auth.users` identity and stores watch/wearable biometric samples
-- (Heart Rate, HRV RMSSD, SpO2, Respiratory Rate) via Apple HealthKit,
-- Android Health Connect, Wear OS, or standard BLE GATT heart-rate watches.
-- ============================================================================

-- 1. Cross-app suite activity ledger (shared by Horizon Breath, Horizon Run, etc.)
create table if not exists public.suite_activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  app_id text not null check (app_id in ('horizon_breath', 'horizon_run', 'horizon_sleep')),
  activity_kind text not null,
  duration_seconds integer not null check (duration_seconds > 0),
  avg_heart_rate_bpm numeric(5, 1) check (avg_heart_rate_bpm is null or avg_heart_rate_bpm between 25 and 240),
  hrv_rmssd_ms numeric(6, 2) check (hrv_rmssd_ms is null or hrv_rmssd_ms between 1 and 400),
  metadata jsonb not null default '{}'::jsonb,
  recorded_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_suite_activities_user_app_time
  on public.suite_activities (user_id, app_id, recorded_at desc);

alter table public.suite_activities enable row level security;
alter table public.suite_activities force row level security;

create policy "suite_activities_select_own"
  on public.suite_activities for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "suite_activities_insert_own"
  on public.suite_activities for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "suite_activities_delete_own"
  on public.suite_activities for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- 2. Watch & wearable biometric samples (Apple Watch, Wear OS, Garmin/BLE HR straps)
create table if not exists public.wearable_biometrics (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  source_provider text not null
    check (source_provider in ('apple_healthkit', 'android_health_connect', 'ble_gatt_hr', 'wear_os', 'manual')),
  device_name text not null default '',
  heart_rate_bpm numeric(5, 1) check (heart_rate_bpm is null or heart_rate_bpm between 25 and 240),
  hrv_rmssd_ms numeric(6, 2) check (hrv_rmssd_ms is null or hrv_rmssd_ms between 1 and 400),
  respiratory_rate_rpm numeric(4, 1) check (respiratory_rate_rpm is null or respiratory_rate_rpm between 4 and 60),
  spo2_percent numeric(4, 1) check (spo2_percent is null or spo2_percent between 50 and 100),
  session_id uuid references public.breathing_sessions(id) on delete set null,
  sampled_at timestamptz not null default timezone('utc', now())
);

create index if not exists idx_wearable_biometrics_user_sampled
  on public.wearable_biometrics (user_id, sampled_at desc);

alter table public.wearable_biometrics enable row level security;
alter table public.wearable_biometrics force row level security;

create policy "wearable_biometrics_select_own"
  on public.wearable_biometrics for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "wearable_biometrics_insert_own"
  on public.wearable_biometrics for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "wearable_biometrics_delete_own"
  on public.wearable_biometrics for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- Include suite & wearable tables in account deletion RPC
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

  delete from public.wearable_biometrics where user_id = v_uid;
  delete from public.suite_activities where user_id = v_uid;
  delete from public.user_consents where user_id = v_uid;
  delete from public.reminders where user_id = v_uid;
  delete from public.favorites where user_id = v_uid;
  delete from public.breathing_sessions where user_id = v_uid;
  delete from public.lung_tests where user_id = v_uid;
  delete from public.profiles where id = v_uid;
end;
$$;
