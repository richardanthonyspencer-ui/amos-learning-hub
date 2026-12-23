-- AMOS LMS: student registration, age bands, enrolment and course progress.
-- Roles are assigned server-side. User-supplied metadata can never grant mentor access.

alter table public.profiles
  add column if not exists age_band text,
  add column if not exists enrolment_status text not null default 'active';

alter table public.profiles
  drop constraint if exists profiles_age_band_check,
  add constraint profiles_age_band_check
    check (age_band is null or age_band in ('13-15','16-17','18-24','25-34','35+')),
  drop constraint if exists profiles_enrolment_status_check,
  add constraint profiles_enrolment_status_check
    check (enrolment_status in ('pending','active','rejected'));

create table if not exists public.course_enrolments (
  student_id uuid not null references public.profiles(user_id) on delete cascade,
  course_slug text not null,
  enrolment_status text not null default 'pending'
    check (enrolment_status in ('pending','active','rejected')),
  enrolled_at timestamptz not null default now(),
  primary key (student_id, course_slug),
  constraint course_enrolments_course_check check (course_slug = 'AAU-CYB-001')
);

create table if not exists public.course_progress (
  student_id uuid not null references public.profiles(user_id) on delete cascade,
  course_slug text not null,
  topic_number smallint not null check (topic_number between 1 and 12),
  completed boolean not null default false,
  quiz_passed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (student_id, course_slug, topic_number),
  constraint course_progress_course_check check (course_slug = 'AAU-CYB-001')
);

alter table public.course_enrolments enable row level security;
alter table public.course_progress enable row level security;

revoke all on public.course_enrolments from anon, authenticated;
revoke all on public.course_progress from anon, authenticated;
grant select on public.course_enrolments to authenticated;
grant update (enrolment_status) on public.course_enrolments to authenticated;
grant select, insert, update on public.course_progress to authenticated;
grant update (enrolment_status) on public.profiles to authenticated;

drop policy if exists "student reads own enrolment or mentor reads all" on public.course_enrolments;
create policy "student reads own enrolment or mentor reads all"
on public.course_enrolments for select to authenticated
using (student_id = (select auth.uid()) or (select private.is_mentor()));

drop policy if exists "mentor manages enrolment status" on public.course_enrolments;
create policy "mentor manages enrolment status"
on public.course_enrolments for update to authenticated
using ((select private.is_mentor()))
with check ((select private.is_mentor()));

drop policy if exists "student reads own course progress or mentor reads all" on public.course_progress;
create policy "student reads own course progress or mentor reads all"
on public.course_progress for select to authenticated
using (student_id = (select auth.uid()) or (select private.is_mentor()));

drop policy if exists "active student writes own course progress" on public.course_progress;
create policy "active student writes own course progress"
on public.course_progress for insert to authenticated
with check (
  student_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid())
      and p.role = 'student'
      and p.enrolment_status = 'active'
  )
);

drop policy if exists "active student updates own course progress" on public.course_progress;
create policy "active student updates own course progress"
on public.course_progress for update to authenticated
using (
  student_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid())
      and p.role = 'student'
      and p.enrolment_status = 'active'
  )
)
with check (
  student_id = (select auth.uid())
  and exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid())
      and p.role = 'student'
      and p.enrolment_status = 'active'
  )
);

drop policy if exists "mentor approves student profiles" on public.profiles;
create policy "mentor approves student profiles"
on public.profiles for update to authenticated
using ((select private.is_mentor()))
with check ((select private.is_mentor()));

create or replace function private.handle_new_amos_student()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_name text;
  v_age_band text;
  v_status text;
begin
  v_name := nullif(trim(coalesce(new.raw_user_meta_data ->> 'display_name', '')), '');
  v_age_band := new.raw_user_meta_data ->> 'age_band';

  if v_age_band not in ('13-15','16-17','18-24','25-34','35+') then
    raise exception 'A valid age range is required for AMOS student registration.';
  end if;

  if char_length(coalesce(v_name, '')) < 1 or char_length(v_name) > 60 then
    raise exception 'Please provide a name between 1 and 60 characters.';
  end if;

  v_status := case when v_age_band in ('13-15','16-17') then 'pending' else 'active' end;

  insert into public.profiles (user_id, display_name, role, age_band, enrolment_status)
  values (new.id, v_name, 'student', v_age_band, v_status);

  insert into public.course_enrolments (student_id, course_slug, enrolment_status)
  values (new.id, 'AAU-CYB-001', v_status);

  return new;
end;
$$;

revoke all on function private.handle_new_amos_student() from public, anon, authenticated;
drop trigger if exists on_auth_user_created_amos_student on auth.users;
create trigger on_auth_user_created_amos_student
after insert on auth.users
for each row execute function private.handle_new_amos_student();
