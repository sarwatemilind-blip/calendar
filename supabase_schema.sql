
-- Adonis Doctor Calendar Studio
-- Supabase database schema for production
-- Run this in Supabase SQL Editor.

create extension if not exists pgcrypto;

create table if not exists public.mrs (
  id uuid primary key default gen_random_uuid(),
  employee_code text unique,
  name text not null,
  hq text,
  state text,
  email text unique,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.calendars (
  id uuid primary key default gen_random_uuid(),
  mr_id uuid references public.mrs(id) on delete set null,
  doctor_name text,
  specialty text,
  year integer not null,
  theme text not null check (theme in ('festival','tourist','seasonal')),
  original_photo_path text,
  cutout_photo_path text,
  pdf_path text,
  status text not null default 'draft'
    check (status in ('draft','submitted','approved','rejected')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists calendars_mr_id_idx on public.calendars(mr_id);
create index if not exists calendars_year_idx on public.calendars(year);
create index if not exists calendars_status_idx on public.calendars(status);
create index if not exists calendars_created_at_idx on public.calendars(created_at desc);

-- Automatically maintain updated_at.
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists calendars_set_updated_at on public.calendars;
create trigger calendars_set_updated_at
before update on public.calendars
for each row execute function public.set_updated_at();

-- Storage buckets.
insert into storage.buckets (id, name, public)
values
  ('doctor-photos', 'doctor-photos', false),
  ('calendar-pdfs', 'calendar-pdfs', false)
on conflict (id) do nothing;

-- RLS.
alter table public.mrs enable row level security;
alter table public.calendars enable row level security;

-- Admin service-role operations should bypass RLS.
-- For the browser anon/authenticated client, keep policies restrictive.
-- These policies allow an authenticated MR to read his own MR record and
-- create/read/update calendars belonging to that MR.
drop policy if exists "MR reads own profile" on public.mrs;
create policy "MR reads own profile"
on public.mrs for select
to authenticated
using (email = auth.jwt()->>'email');

drop policy if exists "MR reads own calendars" on public.calendars;
create policy "MR reads own calendars"
on public.calendars for select
to authenticated
using (
  mr_id in (
    select id from public.mrs where email = auth.jwt()->>'email'
  )
);

drop policy if exists "MR creates own calendars" on public.calendars;
create policy "MR creates own calendars"
on public.calendars for insert
to authenticated
with check (
  mr_id in (
    select id from public.mrs where email = auth.jwt()->>'email'
  )
);

drop policy if exists "MR updates own calendars" on public.calendars;
create policy "MR updates own calendars"
on public.calendars for update
to authenticated
using (
  mr_id in (
    select id from public.mrs where email = auth.jwt()->>'email'
  )
)
with check (
  mr_id in (
    select id from public.mrs where email = auth.jwt()->>'email'
  )
);

-- Storage policies for authenticated users.
drop policy if exists "Authenticated upload doctor photos" on storage.objects;
create policy "Authenticated upload doctor photos"
on storage.objects for insert
to authenticated
with check (bucket_id = 'doctor-photos');

drop policy if exists "Authenticated read doctor photos" on storage.objects;
create policy "Authenticated read doctor photos"
on storage.objects for select
to authenticated
using (bucket_id = 'doctor-photos');

drop policy if exists "Authenticated upload calendar pdfs" on storage.objects;
create policy "Authenticated upload calendar pdfs"
on storage.objects for insert
to authenticated
with check (bucket_id = 'calendar-pdfs');

drop policy if exists "Authenticated read calendar pdfs" on storage.objects;
create policy "Authenticated read calendar pdfs"
on storage.objects for select
to authenticated
using (bucket_id = 'calendar-pdfs');
