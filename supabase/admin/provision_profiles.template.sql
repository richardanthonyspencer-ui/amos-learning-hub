-- AMOS account-to-role provisioning template.
-- Run only AFTER the mentor and student accounts have been created in
-- Supabase Authentication -> Users.
-- Replace both email placeholders and display names before running.
-- Never commit a completed copy containing real email addresses to this public repo.

begin;

do $$
declare
  mentor_user_id uuid;
  student_user_id uuid;
begin
  select id into mentor_user_id
  from auth.users
  where lower(email) = lower('REPLACE_WITH_MENTOR_EMAIL');

  select id into student_user_id
  from auth.users
  where lower(email) = lower('REPLACE_WITH_STUDENT_EMAIL');

  if mentor_user_id is null then
    raise exception 'Mentor account not found. Create it in Supabase Auth first.';
  end if;

  if student_user_id is null then
    raise exception 'Student account not found. Create it in Supabase Auth first.';
  end if;

  if mentor_user_id = student_user_id then
    raise exception 'Mentor and student email addresses must belong to different accounts.';
  end if;

  insert into public.profiles (user_id, display_name, role)
  values (mentor_user_id, 'AMOS Mentor', 'mentor')
  on conflict (user_id) do nothing;

  insert into public.profiles (user_id, display_name, role)
  values (student_user_id, 'Student', 'student')
  on conflict (user_id) do nothing;

  if not exists (
    select 1 from public.profiles
    where user_id = mentor_user_id and role = 'mentor'
  ) then
    raise exception 'Existing mentor profile has a conflicting role. No role was overwritten.';
  end if;

  if not exists (
    select 1 from public.profiles
    where user_id = student_user_id and role = 'student'
  ) then
    raise exception 'Existing student profile has a conflicting role. No role was overwritten.';
  end if;
end $$;

commit;

-- Verify only role/display-name metadata, not credentials:
select p.display_name, p.role, u.email
from public.profiles p
join auth.users u on u.id = p.user_id
where lower(u.email) in (
  lower('REPLACE_WITH_MENTOR_EMAIL'),
  lower('REPLACE_WITH_STUDENT_EMAIL')
)
order by p.role;
