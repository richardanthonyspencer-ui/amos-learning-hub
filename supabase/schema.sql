-- AMOS secure submission schema
-- Run once in Supabase SQL Editor. Review before production use.

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 60),
  role text not null check (role in ('mentor','student')),
  created_at timestamptz not null default now()
);

create table if not exists public.missions (
  slug text primary key,
  title text not null,
  description text not null,
  published boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.submissions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(user_id),
  mission_slug text not null references public.missions(slug),
  answers jsonb not null check (jsonb_typeof(answers) = 'object'),
  submitted_at timestamptz not null default now(),
  status text not null default 'submitted' check (status in ('submitted','reviewed')),
  mentor_feedback text,
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(user_id)
);

create index if not exists submissions_student_date_idx
  on public.submissions(student_id, submitted_at desc);
create index if not exists submissions_date_idx
  on public.submissions(submitted_at desc);

alter table public.profiles enable row level security;
alter table public.missions enable row level security;
alter table public.submissions enable row level security;

-- Remove broad default access. Authenticated users receive only the grants below.
revoke all on public.profiles from anon, authenticated;
revoke all on public.missions from anon, authenticated;
revoke all on public.submissions from anon, authenticated;

grant select on public.profiles to authenticated;
grant select on public.missions to authenticated;
-- Revoke any previous table-wide update grant, including on re-runs.
revoke update on public.submissions from authenticated;
grant select, insert on public.submissions to authenticated;
grant update (status, mentor_feedback, reviewed_at, reviewed_by)
  on public.submissions to authenticated;

create schema if not exists private;

-- SECURITY DEFINER is used only to read the caller's role without recursive RLS.
-- The function has a fixed empty search_path and no user-controlled dynamic SQL.
create or replace function private.is_mentor()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    where p.user_id = (select auth.uid())
      and p.role = 'mentor'
  );
$$;

revoke all on function private.is_mentor() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.is_mentor() to authenticated;

drop policy if exists "profile owner or mentor can read profiles" on public.profiles;
create policy "profile owner or mentor can read profiles"
on public.profiles for select to authenticated
using (user_id = (select auth.uid()) or (select private.is_mentor()));

drop policy if exists "signed-in users read published missions" on public.missions;
create policy "signed-in users read published missions"
on public.missions for select to authenticated
using (published = true or (select private.is_mentor()));

drop policy if exists "student reads own submissions or mentor reads all" on public.submissions;
create policy "student reads own submissions or mentor reads all"
on public.submissions for select to authenticated
using (student_id = (select auth.uid()) or (select private.is_mentor()));

drop policy if exists "student submits own work without mentor fields" on public.submissions;
create policy "student submits own work without mentor fields"
on public.submissions for insert to authenticated
with check (
  student_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid()) and p.role = 'student'
  )
  and status = 'submitted'
  and mentor_feedback is null
  and reviewed_at is null
  and reviewed_by is null
  and exists (
    select 1 from public.missions m
    where m.slug = mission_slug and m.published = true
  )
);

drop policy if exists "mentor reviews submissions" on public.submissions;
create policy "mentor reviews submissions"
on public.submissions for update to authenticated
using ((select private.is_mentor()))
with check (
  (select private.is_mentor())
  and status in ('submitted','reviewed')
  and (reviewed_by is null or reviewed_by = (select auth.uid()))
);

-- Mission 001 is the first published assignment.
insert into public.missions (slug, title, description, published)
values (
  'mission-001',
  'Know Your Mind',
  'A starting assessment to understand interests, existing experience and learning goals.',
  true
)
on conflict (slug) do update
set title = excluded.title,
    description = excluded.description,
    published = excluded.published;

-- IMPORTANT:
-- Create mentor and student accounts in Supabase Authentication first.
-- Then add their UUIDs to public.profiles using the SQL Editor, for example:
--
-- insert into public.profiles (user_id, display_name, role)
-- values ('AUTH-USER-UUID-HERE', 'Mentor', 'mentor');
--
-- insert into public.profiles (user_id, display_name, role)
-- values ('AUTH-USER-UUID-HERE', 'Student', 'student');
--
-- Do not create a public profile signup route. Only an administrator should assign roles.


-- Students may submit only ownership, mission, and answer data.
-- Status and submitted_at use database defaults; mentor review fields remain mentor-controlled.
revoke insert on table public.submissions from authenticated;
grant insert (student_id, mission_slug, answers)
on table public.submissions to authenticated;
