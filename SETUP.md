# Agentic Angels University — setup and operating guide

## Live system

- Public university: https://richardanthonyspencer-ui.github.io/amos-learning-hub/
- Student registration and sign-in: https://richardanthonyspencer-ui.github.io/amos-learning-hub/app.html
- Cybersecurity course AAU-CYB-001: https://richardanthonyspencer-ui.github.io/amos-learning-hub/cybersecurity-course.html
- GitHub source: https://github.com/richardanthonyspencer-ui/amos-learning-hub
- Supabase project: https://supabase.com/dashboard/project/gmzssowawzwctrwpeohq

## How it works

The public site is branded Agentic Angels University. GitHub Pages hosts the static front end; Supabase provides authentication, the database and row-level security. Students do not need GitHub accounts.

The portal now includes:
- Public student registration with name, email, password and age range.
- Server-assigned student role. Public signup cannot create a mentor/admin.
- Age ranges rather than full dates of birth.
- Students aged 13–17 are placed in pending status for administrator review. Under-13 registration is not offered.
- Administrator student register with age range, enrolment state and cybersecurity course progress.
- Administrator approval of pending enrolments.
- Student workspace, course link, submission history and mentor feedback.
- Student preview for the administrator.
- Cybersecurity course progress and passed knowledge checks sync to the student's record when signed in and enrolled.

## Student experience

1. Student visits the university homepage and selects Student & Mentor Login.
2. Student creates an account using their name, email, password and age range.
3. Adult accounts (18+) are activated automatically after email confirmation if email confirmation is enabled.
4. Accounts for ages 13–17 are created as pending. The administrator reviews and approves them before course access is enabled.
5. Student signs in, opens the course and completes the 12 topic modules. Course completion and quiz pass records sync to Supabase.
6. Student can return on another device and see progress after signing in.

Students under 13 cannot register through the public portal. Do not create an account for a child under 13 without a separate, lawful parent/guardian process and appropriate safeguards.

## Administrator experience

Sign in using the existing AMOS mentor account. The mentor workspace includes:
- Student register: names, age ranges, registration dates, enrolment status and topic completion counts.
- Approve enrolment: activates a pending student and their AAU-CYB-001 course enrolment.
- Student submissions: read student work and save mentor feedback.
- Preview as Student 001: test the student-facing mission form without changing student records.

Never share the mentor account with students. Student roles are assigned by a database trigger and cannot be selected in the signup form.

## Course materials

Course AAU-CYB-001 is branded and published as an Agentic Angels University course. The course links to OER Commons resources at source. Check each original resource's licence before copying, adapting or redistributing it. The current course is a non-accredited learning course; completion records are not an independently verified professional certification.

## Technical and security notes

- Existing Supabase project reference: gmzssowawzwctrwpeohq, region Tokyo (ap-northeast-1). Do not create a second project for this pilot.
- Browser code contains only the Supabase publishable key. Never expose a service-role or secret key.
- RLS is enabled on profiles, missions, submissions, course_enrolments and course_progress.
- Students can read their own profile, enrolment, submissions and progress. Mentors can read the student register and all course progress.
- Students can write only their own course progress when their enrolment is active.
- Mentors alone can approve enrolments and review submissions.
- Signup creates a profile with role='student' server-side. User-editable metadata is never used to grant mentor privileges.
- Age range is self-reported. It is not identity or age verification.
- Under-18 enrolments remain pending for administrator review. Do not treat a checkbox or self-declaration as verified guardian consent.
- Keep student data minimal. Agree retention and deletion procedures before public launch. Follow applicable privacy, child-safety and education requirements in each country where students enrol.

## Deployment

GitHub Pages publishes commits from the main branch. The Supabase schema migration is recorded in `supabase/migrations/20261223113000_amos_lms_student_registration_and_progress.sql`. The database changes have also been applied to the existing Supabase project and verified by checking the new tables, columns and RLS policies.

After future changes, check the repository's Actions tab and test the live site. A successful GitHub commit is not proof that Pages has finished deploying.

## Known follow-up

- Verify the live registration flow with a controlled test email account.
- Configure a custom SMTP provider if branded authentication emails are required. Supabase Free plan default SMTP may not allow custom auth email templates.
- Enable Supabase leaked-password protection in Authentication settings.
- Before enrolling minors, implement and document a parent/guardian approval process appropriate to the relevant jurisdiction.
- Test the live portal with separate student and mentor accounts before inviting the public.

## Official references

- Supabase authentication: https://supabase.com/docs/guides/auth
- Supabase row-level security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase security checklist: https://supabase.com/docs/guides/deployment/going-into-prod
- OER Commons cybersecurity collection: https://oercommons.org/browse?f.keyword=cybersecurity
