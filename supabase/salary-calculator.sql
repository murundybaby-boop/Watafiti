-- WATAFITI Salary Calculator: run this script once in Supabase SQL Editor.
create table if not exists public.salary_records (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  pay_month text not null,
  daily_rate numeric(14,2) not null default 0 check (daily_rate >= 0),
  normal_days numeric(7,2) not null default 0 check (normal_days >= 0),
  double_days numeric(7,2) not null default 0 check (double_days >= 0),
  hours_per_day numeric(5,2) not null default 8 check (hours_per_day > 0 and hours_per_day <= 24),
  overtime_hours numeric(8,2) not null default 0 check (overtime_hours >= 0),
  overtime_multiplier numeric(4,2) not null default 1.5 check (overtime_multiplier >= 0),
  nssf_rate numeric(5,2) not null default 10 check (nssf_rate >= 0 and nssf_rate <= 100),
  other_deductions numeric(14,2) not null default 0 check (other_deductions >= 0),
  gross numeric(14,2) not null default 0,
  nssf_amount numeric(14,2) not null default 0,
  paye_amount numeric(14,2) not null default 0,
  take_home numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint salary_records_user_month_unique unique (user_id, pay_month)
);

alter table public.salary_records drop constraint if exists salary_records_pay_month_check;
alter table public.salary_records add constraint salary_records_pay_month_check check (pay_month ~ '^[0-9]{4}-(0[1-9]|1[0-2])

drop policy if exists "Users can read own salary records" on public.salary_records;
create policy "Users can read own salary records"
  on public.salary_records for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own salary records" on public.salary_records;
create policy "Users can insert own salary records"
  on public.salary_records for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own salary records" on public.salary_records;
create policy "Users can update own salary records"
  on public.salary_records for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own salary records" on public.salary_records;
create policy "Users can delete own salary records"
  on public.salary_records for delete to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.salary_records to authenticated;
);

alter table public.salary_records enable row level security;

drop policy if exists "Users can read own salary records" on public.salary_records;
create policy "Users can read own salary records"
  on public.salary_records for select to authenticated
  using (auth.uid() = user_id);

drop policy if exists "Users can insert own salary records" on public.salary_records;
create policy "Users can insert own salary records"
  on public.salary_records for insert to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "Users can update own salary records" on public.salary_records;
create policy "Users can update own salary records"
  on public.salary_records for update to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "Users can delete own salary records" on public.salary_records;
create policy "Users can delete own salary records"
  on public.salary_records for delete to authenticated
  using (auth.uid() = user_id);

grant select, insert, update, delete on public.salary_records to authenticated;
