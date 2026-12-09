-- Matchday HQ: one row per signed-in person holding their teams, picks, props and parlays.
create table if not exists public.user_data (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  teams      jsonb default '[]'::jsonb,
  picks      jsonb default '{}'::jsonb,
  props      jsonb default '{}'::jsonb,
  parlays    jsonb default '{}'::jsonb,
  updated_at timestamptz default now()
);

alter table public.user_data enable row level security;

-- Each person can only see and change their own row.
create policy "own row: read"   on public.user_data for select using (auth.uid() = user_id);
create policy "own row: insert" on public.user_data for insert with check (auth.uid() = user_id);
create policy "own row: update" on public.user_data for update using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "own row: delete" on public.user_data for delete using (auth.uid() = user_id);
