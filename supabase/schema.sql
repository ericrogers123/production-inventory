-- Production Inventory: Supabase schema
-- Run this entire file in Supabase Dashboard -> SQL Editor -> New query.
-- Security is enforced by Row Level Security. Never put a service_role key in the browser.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  role text not null default 'member' check (role in ('admin','manager','member')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id, full_name, role)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', split_part(new.email, '@', 1)),
    'member'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

create table if not exists public.equipment (
  id uuid primary key default gen_random_uuid(),
  asset_tag text not null unique,
  name text not null,
  category text not null default 'Other',
  brand text,
  serial_number text,
  location text,
  condition text not null default 'Good' check (condition in ('Good','Fair','Needs service')),
  status text not null default 'Available' check (status in ('Available','Checked out','Maintenance')),
  notes text,
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.checkouts (
  id uuid primary key default gen_random_uuid(),
  equipment_id uuid not null references public.equipment(id),
  checked_out_by uuid not null references public.profiles(id),
  holder_name text not null default '',
  checked_out_at timestamptz not null default now(),
  due_at date,
  returned_at timestamptz,
  project text,
  created_at timestamptz not null default now()
);

create unique index if not exists one_open_checkout_per_equipment
  on public.checkouts(equipment_id) where returned_at is null;

create table if not exists public.activity (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id),
  equipment_id uuid references public.equipment(id) on delete set null,
  action text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create or replace function public.current_user_role()
returns text
language sql
stable
security definer
set search_path = ''
as $$
  select role from public.profiles where id = auth.uid()
$$;

create or replace function public.is_manager_or_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(public.current_user_role() in ('manager','admin'), false)
$$;

alter table public.profiles enable row level security;
alter table public.equipment enable row level security;
alter table public.checkouts enable row level security;
alter table public.activity enable row level security;

-- Authenticated teammates can see profiles and inventory.
drop policy if exists "profiles readable by teammates" on public.profiles;
create policy "profiles readable by teammates" on public.profiles
  for select to authenticated using (true);

drop policy if exists "users update own profile" on public.profiles;
create policy "users update own profile" on public.profiles
  for update to authenticated using (id = auth.uid())
  with check (id = auth.uid() and role = (select role from public.profiles p where p.id = auth.uid()));

drop policy if exists "authenticated read equipment" on public.equipment;
create policy "authenticated read equipment" on public.equipment
  for select to authenticated using (true);

drop policy if exists "managers manage equipment" on public.equipment;
create policy "managers manage equipment" on public.equipment
  for all to authenticated using (public.is_manager_or_admin())
  with check (public.is_manager_or_admin());

drop policy if exists "authenticated read checkouts" on public.checkouts;
create policy "authenticated read checkouts" on public.checkouts
  for select to authenticated using (true);

drop policy if exists "members create own checkouts" on public.checkouts;
create policy "members create own checkouts" on public.checkouts
  for insert to authenticated with check (
    checked_out_by = auth.uid()
    and returned_at is null
    and exists (select 1 from public.equipment e where e.id = equipment_id and e.status = 'Available')
  );

drop policy if exists "members return own or managers manage checkouts" on public.checkouts;
create policy "members return own or managers manage checkouts" on public.checkouts
  for update to authenticated using (
    checked_out_by = auth.uid() or public.is_manager_or_admin()
  ) with check (
    checked_out_by = auth.uid() or public.is_manager_or_admin()
  );

drop policy if exists "authenticated read activity" on public.activity;
create policy "authenticated read activity" on public.activity
  for select to authenticated using (true);

drop policy if exists "authenticated add activity" on public.activity;
create policy "authenticated add activity" on public.activity
  for insert to authenticated with check (actor_id = auth.uid());

-- First administrator: after creating your own account, run the one-time
-- promotion statement in the setup guide, replacing the email address.
