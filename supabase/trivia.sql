-- Matchday HQ Trivia: the shared Daily Challenge and everyone's scores. Safe to run more than once.
-- Uses the same "profiles" table as Pick'em for display names (run pickem.sql first if you haven't).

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

-- 1) Each day's questions, saved by the first person to open the Daily Challenge so everyone gets the same 10
create table if not exists public.trivia_days (
  day        date primary key,
  questions  jsonb not null,
  created_at timestamptz default now()
);
alter table public.trivia_days enable row level security;
drop policy if exists "trivia days: read" on public.trivia_days;
drop policy if exists "trivia days: add" on public.trivia_days;
create policy "trivia days: read" on public.trivia_days for select to authenticated using (true);
create policy "trivia days: add"  on public.trivia_days for insert to authenticated with check (day between current_date - 1 and current_date + 1);
grant select, insert on public.trivia_days to authenticated;

-- 2) Scores: one Daily Challenge result per player per day; everyone can see them, nobody can change them afterwards
create table if not exists public.trivia_scores (
  user_id    uuid not null references auth.users(id) on delete cascade,
  day        date not null,
  correct    int  not null check (correct between 0 and 10),
  total      int  not null check (total between 1 and 10),
  ms         int  not null check (ms >= 0),
  created_at timestamptz default now(),
  primary key (user_id, day)
);
alter table public.trivia_scores enable row level security;
drop policy if exists "trivia scores: read" on public.trivia_scores;
drop policy if exists "trivia scores: add own" on public.trivia_scores;
create policy "trivia scores: read"    on public.trivia_scores for select to authenticated using (true);
create policy "trivia scores: add own" on public.trivia_scores for insert to authenticated with check (auth.uid() = user_id and day between current_date - 1 and current_date + 1);
grant select, insert on public.trivia_scores to authenticated;
