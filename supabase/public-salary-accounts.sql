-- WATAFITI public salary accounts + administrator approval
-- Run once in Supabase SQL Editor. Safe to re-run.
create table if not exists public.salary_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  status text not null default 'pending' check (status in ('pending','approved','suspended','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.salary_profiles enable row level security;

create or replace function public.watafiti_is_admin()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.admin_users a where a.user_id=auth.uid()); $$;
create or replace function public.watafiti_salary_approved()
returns boolean language sql stable security definer set search_path=''
as $$ select exists(select 1 from public.salary_profiles p where p.user_id=auth.uid() and p.status='approved'); $$;
revoke all on function public.watafiti_is_admin() from public;
revoke all on function public.watafiti_salary_approved() from public;
grant execute on function public.watafiti_is_admin() to authenticated;
grant execute on function public.watafiti_salary_approved() to authenticated;

drop policy if exists "Salary profile owner or admin can read" on public.salary_profiles;
create policy "Salary profile owner or admin can read" on public.salary_profiles
for select to authenticated using (user_id=auth.uid() or public.watafiti_is_admin());
drop policy if exists "Admins manage salary profiles" on public.salary_profiles;
create policy "Admins manage salary profiles" on public.salary_profiles
for update to authenticated using (public.watafiti_is_admin()) with check (public.watafiti_is_admin());
grant select, update on public.salary_profiles to authenticated;

create or replace function public.watafiti_new_salary_profile()
returns trigger language plpgsql security definer set search_path=''
as $$
begin
 insert into public.salary_profiles(user_id,email,status)
 values(new.id,coalesce(new.email,''),'pending')
 on conflict(user_id) do update set email=excluded.email;
 return new;
end;
$$;
drop trigger if exists watafiti_new_salary_profile on auth.users;
create trigger watafiti_new_salary_profile after insert on auth.users
for each row execute function public.watafiti_new_salary_profile();

-- Ensure existing Admin accounts can continue using their private calculator.
insert into public.salary_profiles(user_id,email,status)
select u.id,coalesce(u.email,''),'approved'
from auth.users u join public.admin_users a on a.user_id=u.id
on conflict(user_id) do update set email=excluded.email,status='approved';

-- Recreate salary-data policies: own records only, and only after approval
drop policy if exists "Users can read own salary records" on public.salary_records;
drop policy if exists "Users can insert own salary records" on public.salary_records;
drop policy if exists "Users can update own salary records" on public.salary_records;
drop policy if exists "Users can delete own salary records" on public.salary_records;
create policy "Approved users read own salary records" on public.salary_records for select to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users insert own salary records" on public.salary_records for insert to authenticated
with check (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users update own salary records" on public.salary_records for update to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()))
with check (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users delete own salary records" on public.salary_records for delete to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));

drop policy if exists "Users can read own salary daily entries" on public.salary_daily_entries;
drop policy if exists "Users can insert own salary daily entries" on public.salary_daily_entries;
drop policy if exists "Users can update own salary daily entries" on public.salary_daily_entries;
drop policy if exists "Users can delete own salary daily entries" on public.salary_daily_entries;
create policy "Approved users read own salary daily entries" on public.salary_daily_entries for select to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users insert own salary daily entries" on public.salary_daily_entries for insert to authenticated
with check (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users update own salary daily entries" on public.salary_daily_entries for update to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()))
with check (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
create policy "Approved users delete own salary daily entries" on public.salary_daily_entries for delete to authenticated
using (auth.uid()=user_id and (public.watafiti_salary_approved() or public.watafiti_is_admin()));
