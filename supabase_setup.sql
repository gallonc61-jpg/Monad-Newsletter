-- =============================================================
-- Paid Newsletter Platform — Supabase schema
-- Run this in the Supabase SQL Editor.
-- Permissive RLS policies are intentional for now; tighten later.
-- =============================================================

-- ---------- Tables ----------

create table if not exists public.profiles (
  id              uuid primary key references auth.users(id) on delete cascade,
  wallet_address  text,
  display_name    text,
  created_at      timestamptz not null default now()
);

create table if not exists public.posts (
  id           uuid primary key default gen_random_uuid(),
  creator_id   uuid not null references public.profiles(id) on delete cascade,
  title        text not null,
  cover_path   text,
  body         text,
  price_mon    numeric not null default 0,
  created_at   timestamptz not null default now()
);

create table if not exists public.subscriptions (
  id               uuid primary key default gen_random_uuid(),
  subscriber_id    uuid not null references public.profiles(id) on delete cascade,
  creator_id       uuid not null references public.profiles(id) on delete cascade,
  tx_hash          text not null unique,
  paid_amount_mon  numeric not null,
  created_at       timestamptz not null default now()
);

-- ---------- Auto-create profile row on signup ----------

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------- RLS ----------

alter table public.profiles      enable row level security;
alter table public.posts         enable row level security;
alter table public.subscriptions enable row level security;

-- Permissive policies (TIGHTEN LATER).
-- Each policy allows any authenticated user to do anything.
-- Drop & rewrite these once your access rules are finalized.

drop policy if exists "permissive_all" on public.profiles;
create policy "permissive_all"
  on public.profiles
  for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "permissive_all" on public.posts;
create policy "permissive_all"
  on public.posts
  for all
  to authenticated
  using (true)
  with check (true);

drop policy if exists "permissive_all" on public.subscriptions;
create policy "permissive_all"
  on public.subscriptions
  for all
  to authenticated
  using (true)
  with check (true);
