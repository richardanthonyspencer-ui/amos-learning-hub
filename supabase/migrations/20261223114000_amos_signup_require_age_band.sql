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

  if v_age_band is null or v_age_band not in ('13-15','16-17','18-24','25-34','35+') then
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