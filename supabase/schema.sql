-- RYDAR Supabase schema (run in SQL Editor: https://supabase.com/dashboard/project/_/sql)

-- 1) Profile row per auth user
create table if not exists public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  recent_destinations jsonb not null default '[]',
  destination_use_counts jsonb not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create policy "profiles_select_own"
  on public.profiles for select
  using (auth.uid() = id);

create policy "profiles_insert_own"
  on public.profiles for insert
  with check (auth.uid() = id);

create policy "profiles_update_own"
  on public.profiles for update
  using (auth.uid() = id);

-- Auto-create profile on sign-up
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'display_name', split_part(new.email, '@', 1))
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- 2) Saved places (home, work, custom)
create table if not exists public.saved_places (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  kind text not null check (kind in ('home', 'work', 'custom')),
  name text not null default '',
  address text not null default '',
  latitude double precision not null default 0,
  longitude double precision not null default 0,
  venue_name text,
  venue_id text,
  pickup_kind text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists saved_places_user_id_idx on public.saved_places (user_id);

alter table public.saved_places enable row level security;

create policy "saved_places_own"
  on public.saved_places for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- 3) Ride activity (provider opens from comparison)
create table if not exists public.ride_activity (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  provider_code text not null,
  provider_name text not null default '',
  pickup jsonb not null default '{}',
  dropoff jsonb not null default '{}',
  fare numeric(10, 2),
  payment_method text,
  details jsonb not null default '{}',
  opened_at timestamptz not null default now()
);

create index if not exists ride_activity_user_opened_idx
  on public.ride_activity (user_id, opened_at desc);

alter table public.ride_activity enable row level security;

create policy "ride_activity_own"
  on public.ride_activity for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
