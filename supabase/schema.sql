-- PILOT & ATC CMS — run once in Supabase SQL Editor.
-- After creating the admin user in Authentication, copy that user's UUID and run:
-- insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');

create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
alter table public.admin_users enable row level security;

create or replace function public.is_pilot_atc_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;
revoke all on function public.is_pilot_atc_admin() from public;
grant execute on function public.is_pilot_atc_admin() to authenticated;

drop policy if exists "Admins can read own admin record" on public.admin_users;
create policy "Admins can read own admin record" on public.admin_users
for select to authenticated using (user_id = auth.uid());

create table if not exists public.reference_documents (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default 'Other Documents',
  language text not null default 'English',
  edition text,
  description text,
  file_path text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.reference_documents enable row level security;

drop policy if exists "Public can read reference metadata" on public.reference_documents;
create policy "Public can read reference metadata" on public.reference_documents
for select to anon, authenticated using (true);
drop policy if exists "Admins can insert reference metadata" on public.reference_documents;
create policy "Admins can insert reference metadata" on public.reference_documents
for insert to authenticated with check (public.is_pilot_atc_admin());
drop policy if exists "Admins can update reference metadata" on public.reference_documents;
create policy "Admins can update reference metadata" on public.reference_documents
for update to authenticated using (public.is_pilot_atc_admin()) with check (public.is_pilot_atc_admin());
drop policy if exists "Admins can delete reference metadata" on public.reference_documents;
create policy "Admins can delete reference metadata" on public.reference_documents
for delete to authenticated using (public.is_pilot_atc_admin());

create table if not exists public.daily_updates (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  kind text not null default 'notice',
  body text not null,
  is_published boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.daily_updates enable row level security;

drop policy if exists "Public can read published updates" on public.daily_updates;
create policy "Public can read published updates" on public.daily_updates
for select to anon, authenticated using (is_published = true);
drop policy if exists "Admins can read all updates" on public.daily_updates;
create policy "Admins can read all updates" on public.daily_updates
for select to authenticated using (public.is_pilot_atc_admin());
drop policy if exists "Admins can insert updates" on public.daily_updates;
create policy "Admins can insert updates" on public.daily_updates
for insert to authenticated with check (public.is_pilot_atc_admin());
drop policy if exists "Admins can update updates" on public.daily_updates;
create policy "Admins can update updates" on public.daily_updates
for update to authenticated using (public.is_pilot_atc_admin()) with check (public.is_pilot_atc_admin());
drop policy if exists "Admins can delete updates" on public.daily_updates;
create policy "Admins can delete updates" on public.daily_updates
for delete to authenticated using (public.is_pilot_atc_admin());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('reference-files', 'reference-files', true, 52428800, array['application/pdf'])
on conflict (id) do update set public = true, file_size_limit = 52428800, allowed_mime_types = array['application/pdf'];

drop policy if exists "Admins can upload reference files" on storage.objects;
create policy "Admins can upload reference files" on storage.objects
for insert to authenticated with check (bucket_id = 'reference-files' and public.is_pilot_atc_admin());
drop policy if exists "Admins can update reference files" on storage.objects;
create policy "Admins can update reference files" on storage.objects
for update to authenticated using (bucket_id = 'reference-files' and public.is_pilot_atc_admin()) with check (bucket_id = 'reference-files' and public.is_pilot_atc_admin());
drop policy if exists "Admins can delete reference files" on storage.objects;
create policy "Admins can delete reference files" on storage.objects
for delete to authenticated using (bucket_id = 'reference-files' and public.is_pilot_atc_admin());

grant select on public.reference_documents to anon, authenticated;
grant select on public.daily_updates to anon, authenticated;
grant insert, update, delete on public.reference_documents to authenticated;
grant insert, update, delete on public.daily_updates to authenticated;
