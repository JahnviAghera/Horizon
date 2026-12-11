-- ============================================================================
-- Horizon Breathing Suite — Custom Notifications & Admin Research Insights
-- Migration 0005
-- Enables database-driven notifications (in-app, push queue, email trigger)
-- plus aggregate user & research insights for the GitHub Pages admin console.
-- ============================================================================

create table if not exists public.device_push_tokens (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  platform text not null check (platform in ('ios', 'android', 'web')),
  push_token text not null,
  updated_at timestamptz not null default now(),
  unique (user_id, push_token)
);

create index if not exists idx_device_push_tokens_user_id
  on public.device_push_tokens(user_id);

alter table public.device_push_tokens enable row level security;

create policy "Users manage their own push tokens"
  on public.device_push_tokens for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create table if not exists public.custom_notifications (
  id uuid primary key default gen_random_uuid(),
  -- NULL targets all users matching `segment`; non-null targets a single user.
  user_id uuid references public.profiles(id) on delete cascade,
  title text not null,
  body text not null,
  channel text not null default 'in_app'
    check (channel in ('in_app', 'push', 'email', 'all')),
  segment text not null default 'all'
    check (segment in ('all', 'opted_in_research', 'streak_active', 'inactive_3d', 'direct')),
  deep_link text,
  scheduled_for timestamptz not null default now(),
  sent_at timestamptz,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);

create index if not exists idx_custom_notifications_target
  on public.custom_notifications(user_id, scheduled_for desc);

alter table public.custom_notifications enable row level security;

create policy "Users can read broadcasts or their direct notifications"
  on public.custom_notifications for select to authenticated
  using (user_id is null or (select auth.uid()) = user_id);

create table if not exists public.user_notification_reads (
  notification_id uuid not null references public.custom_notifications(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  read_at timestamptz not null default now(),
  primary key (notification_id, user_id)
);

alter table public.user_notification_reads enable row level security;

create policy "Users track their own notification read state"
  on public.user_notification_reads for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Public Android Closed Testing tester enrollment from the GitHub Pages landing site.
create table if not exists public.closed_beta_testers (
  id uuid primary key default gen_random_uuid(),
  email text not null unique,
  device_model text,
  android_version text,
  source text not null default 'github_pages',
  created_at timestamptz not null default now()
);

alter table public.closed_beta_testers enable row level security;

create policy "Anyone can submit closed beta tester email"
  on public.closed_beta_testers for insert to anon, authenticated
  with check (email ~* '^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$');

create policy "Admins can view closed beta testers"
  on public.closed_beta_testers for select to authenticated
  using (coalesce((auth.jwt() -> 'app_metadata' ->> 'role'), '') = 'admin');

-- Aggregate insights view for the GitHub Pages admin console (only call with admin/service role).
create or replace function public.get_admin_research_insights()
returns jsonb
language plpgsql
security definer
set search_path = public
as $$
declare
  total_users bigint;
  research_users bigint;
  total_sessions bigint;
  completed_sessions bigint;
  avg_exhale numeric;
  avg_stress_drop numeric;
  wearable_samples bigint;
  recent_notifications jsonb;
begin
  -- Restrict client RPC calls unless marked admin in auth metadata.
  if current_user <> 'service_role' and coalesce((auth.jwt() -> 'app_metadata' ->> 'role'), '') <> 'admin' then
    raise exception 'Admin role required';
  end if;

  select count(*) into total_users from public.profiles;
  select count(*) into research_users from public.user_consents where research_opt_in = true and withdrawn_at is null;
  select count(*) into total_sessions from public.breathing_sessions;
  select count(*) into completed_sessions from public.breathing_sessions where adherence_status = 'completed';
  select round(avg(exhale_seconds)::numeric, 2) into avg_exhale from public.lung_tests where opted_out = false and is_valid_sample = true;
  select round(avg(pre_stress_rating - post_stress_rating)::numeric, 2)
    into avg_stress_drop
    from public.breathing_sessions
    where pre_stress_rating is not null and post_stress_rating is not null;
  select count(*) into wearable_samples from public.wearable_biometrics;

  select coalesce(jsonb_agg(row_to_json(n)), '[]'::jsonb)
    into recent_notifications
    from (
      select id, title, body, channel, segment, scheduled_for, sent_at, created_at
      from public.custom_notifications
      order by created_at desc
      limit 15
    ) n;

  return jsonb_build_object(
    'total_users', total_users,
    'research_opt_in_users', research_users,
    'total_sessions', total_sessions,
    'completed_sessions', completed_sessions,
    'adherence_rate_pct', case when total_sessions > 0 then round((completed_sessions::numeric / total_sessions) * 100, 1) else 0 end,
    'avg_exhale_seconds', coalesce(avg_exhale, 0),
    'avg_stress_reduction', coalesce(avg_stress_drop, 0),
    'wearable_samples_count', wearable_samples,
    'recent_notifications', recent_notifications
  );
end;
$$;
