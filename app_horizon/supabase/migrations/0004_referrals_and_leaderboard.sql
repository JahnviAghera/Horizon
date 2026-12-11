-- ============================================================================
-- Horizon Referral Program & Opt-In Community Leaderboard
-- Migration: 0004_referrals_and_leaderboard.sql
--
-- Privacy-first design:
--   • Leaderboard participation is strictly opt-in (`leaderboard_opt_in = false`
--     by default) so no user metrics are visible unless explicitly enabled.
--   • Referral redemption validates against `auth.uid()` and prevents self-referrals.
-- ============================================================================

alter table public.profiles
  add column if not exists referral_code text unique,
  add column if not exists leaderboard_opt_in boolean not null default false,
  add column if not exists leaderboard_alias text not null default '';

-- Populate deterministic 8-char uppercase referral code for new users
create or replace function private.assign_referral_code()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  if new.referral_code is null or new.referral_code = '' then
    new.referral_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  end if;
  return new;
end;
$$;

drop trigger if exists trg_profiles_assign_referral on public.profiles;
create trigger trg_profiles_assign_referral
  before insert on public.profiles
  for each row execute function private.assign_referral_code();

-- 1. Referrals ledger
create table if not exists public.referrals (
  id uuid primary key default gen_random_uuid(),
  referrer_id uuid not null references auth.users(id) on delete cascade,
  referred_user_id uuid not null references auth.users(id) on delete cascade,
  code_used text not null,
  status text not null default 'completed' check (status in ('pending', 'completed')),
  created_at timestamptz not null default timezone('utc', now()),
  unique (referred_user_id),
  check (referrer_id <> referred_user_id)
);

create index if not exists idx_referrals_referrer
  on public.referrals (referrer_id, created_at desc);

alter table public.referrals enable row level security;
alter table public.referrals force row level security;

create policy "referrals_select_participant"
  on public.referrals for select
  to authenticated
  using (
    (select auth.uid()) = referrer_id
    or (select auth.uid()) = referred_user_id
  );

-- 2. Redeem a referral code safely via private helper + authenticated wrapper
create or replace function private.lookup_referrer_by_code(p_code text)
returns uuid
language sql
security definer
set search_path = ''
as $$
  select id from public.profiles
  where upper(referral_code) = upper(trim(p_code))
  limit 1;
$$;

revoke execute on function private.lookup_referrer_by_code(text)
  from public, anon, authenticated, service_role;

create or replace function public.redeem_referral_code(p_code text)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_referrer uuid;
begin
  if v_uid is null then
    raise exception 'Authentication required';
  end if;

  v_referrer := private.lookup_referrer_by_code(p_code);
  if v_referrer is null or v_referrer = v_uid then
    return false;
  end if;

  insert into public.referrals (referrer_id, referred_user_id, code_used, status)
  values (v_referrer, v_uid, upper(trim(p_code)), 'completed')
  on conflict (referred_user_id) do nothing;

  return found;
end;
$$;

revoke execute on function public.redeem_referral_code(text) from public, anon;
grant execute on function public.redeem_referral_code(text) to authenticated;

-- 3. Opt-in leaderboard RPC (never exposes non-opted-in users or emails)
create or replace function public.get_opted_in_leaderboard(p_limit integer default 25)
returns table (
  rank_position bigint,
  alias text,
  total_minutes integer,
  total_sessions integer,
  is_me boolean
)
language sql
security definer
set search_path = ''
as $$
  with caller as (
    select auth.uid() as uid
  ),
  ranked as (
    select
      p.id,
      coalesce(nullif(trim(p.leaderboard_alias), ''), 'Breather #' || substr(p.id::text, 1, 4)) as alias,
      coalesce(round(sum(bs.duration_seconds) / 60.0), 0)::integer as total_minutes,
      count(bs.id)::integer as total_sessions
    from public.profiles p
    left join public.breathing_sessions bs on bs.user_id = p.id
    where p.leaderboard_opt_in = true
    group by p.id, p.leaderboard_alias
  )
  select
    row_number() over (order by r.total_minutes desc, r.total_sessions desc, r.alias asc) as rank_position,
    r.alias,
    r.total_minutes,
    r.total_sessions,
    (r.id = (select uid from caller)) as is_me
  from ranked r
  order by rank_position asc
  limit greatest(1, least(p_limit, 100));
$$;

revoke execute on function public.get_opted_in_leaderboard(integer) from public, anon;
grant execute on function public.get_opted_in_leaderboard(integer) to authenticated;
