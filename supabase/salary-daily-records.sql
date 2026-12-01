-- WATAFITI daily salary/work log
-- Run once in Supabase SQL Editor. Existing monthly salary records are not changed.
create table if not exists public.salary_daily_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  work_date date not null,
  work_type text not null default 'normal' check (work_type in ('normal','double','off')),
  overtime_hours numeric(8,2) not null default 0 check (overtime_hours >= 0),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint salary_daily_entries_user_date_unique unique (user_id, work_date)
);
alter table public.salary_daily_entries enable row level security;
drop policy if exists "Users can read own salary daily entries" on public.salary_daily_entries;
create policy "Users can read own salary daily entries" on public.salary_daily_entries for select to authenticated using (auth.uid() = user_id);
drop policy if exists "Users can insert own salary daily entries" on public.salary_daily_entries;
create policy "Users can insert own salary daily entries" on public.salary_daily_entries for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users can update own salary daily entries" on public.salary_daily_entries;
create policy "Users can update own salary daily entries" on public.salary_daily_entries for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);
drop policy if exists "Users can delete own salary daily entries" on public.salary_daily_entries;
create policy "Users can delete own salary daily entries" on public.salary_daily_entries for delete to authenticated using (auth.uid() = user_id);
grant select, insert, update, delete on public.salary_daily_entries to authenticated;
