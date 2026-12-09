-- Matchday HQ Pick'em: names, picks and shared results. Safe to run more than once.

-- 1) Display names everyone can see on the leaderboard
create table if not exists public.profiles (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  name       text not null check (char_length(name) between 1 and 24),
  updated_at timestamptz default now()
);
alter table public.profiles enable row level security;
drop policy if exists "profiles: read" on public.profiles;
drop policy if exists "profiles: write own" on public.profiles;
drop policy if exists "profiles: update own" on public.profiles;
create policy "profiles: read"       on public.profiles for select to authenticated using (true);
create policy "profiles: write own"  on public.profiles for insert to authenticated with check (auth.uid() = user_id);
create policy "profiles: update own" on public.profiles for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
grant select, insert, update on public.profiles to authenticated;

-- 2) Picks: everyone can see them; you can only add, change or remove your own, and only before kick-off
create table if not exists public.pickem (
  user_id    uuid not null references auth.users(id) on delete cascade,
  sport      text not null,
  event_id   text not null,
  pick       text not null check (pick in ('home','away','draw')),
  ko         timestamptz not null,
  home       text,
  away       text,
  created_at timestamptz default now(),
  primary key (user_id, sport, event_id)
);
alter table public.pickem enable row level security;
drop policy if exists "pickem: read" on public.pickem;
drop policy if exists "pickem: add own before kickoff" on public.pickem;
drop policy if exists "pickem: change own before kickoff" on public.pickem;
drop policy if exists "pickem: remove own before kickoff" on public.pickem;
create policy "pickem: read" on public.pickem for select to authenticated using (true);
create policy "pickem: add own before kickoff" on public.pickem for insert to authenticated with check (auth.uid() = user_id and ko > now());
create policy "pickem: change own before kickoff" on public.pickem for update to authenticated using (auth.uid() = user_id and ko > now()) with check (auth.uid() = user_id and ko > now());
create policy "pickem: remove own before kickoff" on public.pickem for delete to authenticated using (auth.uid() = user_id and ko > now());
grant select, insert, update, delete on public.pickem to authenticated;

-- 3) Final results, filled in by whoever's browser sees the game finish first, so everyone's leaderboard agrees
create table if not exists public.pickem_results (
  sport      text not null,
  event_id   text not null,
  winner     text not null check (winner in ('home','away','draw')),
  score      text,
  updated_at timestamptz default now(),
  primary key (sport, event_id)
);
alter table public.pickem_results enable row level security;
drop policy if exists "results: read" on public.pickem_results;
drop policy if exists "results: add" on public.pickem_results;
create policy "results: read" on public.pickem_results for select to authenticated using (true);
create policy "results: add"  on public.pickem_results for insert to authenticated with check (true);
grant select, insert on public.pickem_results to authenticated;
