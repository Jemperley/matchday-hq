-- Matchday HQ Daily Run (the 7-venue "deep cut" trivia game). Safe to run more than once.

-- 1) Each day's 7 prompts and answer lists, saved by the first player so everyone plays the same run
create table if not exists public.run_days (
  day        date primary key,
  prompts    jsonb not null,
  created_at timestamptz default now()
);
alter table public.run_days enable row level security;
drop policy if exists "run days: read" on public.run_days;
drop policy if exists "run days: add" on public.run_days;
create policy "run days: read" on public.run_days for select to authenticated using (true);
create policy "run days: add"  on public.run_days for insert to authenticated with check (day between current_date - 1 and current_date + 1);
grant select, insert on public.run_days to authenticated;

-- 2) One run per player per day: total distance plus the answers given (friends see them after they've played)
create table if not exists public.run_scores (
  user_id    uuid not null references auth.users(id) on delete cascade,
  day        date not null,
  dist       int  not null check (dist between 0 and 1000),
  answers    jsonb,
  created_at timestamptz default now(),
  primary key (user_id, day)
);
alter table public.run_scores enable row level security;
drop policy if exists "run scores: read" on public.run_scores;
drop policy if exists "run scores: add own" on public.run_scores;
create policy "run scores: read"    on public.run_scores for select to authenticated using (true);
create policy "run scores: add own" on public.run_scores for insert to authenticated with check (auth.uid() = user_id and day between current_date - 1 and current_date + 1);
grant select, insert on public.run_scores to authenticated;
