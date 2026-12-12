# AMOS secure portal: setup guide

## What has been built

- `app.html`: sign-in page, student Mission 001 submission form, student submission history, mentor inbox and feedback.
- `config.js`: single public configuration point for the Supabase project URL and browser-safe publishable key.
- `supabase/migrations/20261213000100_amos_initial_schema.sql`: initial database migration, database tables, role-aware Row Level Security (RLS), restricted mentor update grants and Mission 001 seed record.
- `supabase/schema.sql`: readable reference copy of the schema.
- `index.html`: public AMOS welcome page and downloadable assessment remain available.

The browser app uses only a Supabase publishable key. It must never contain a Supabase secret/service-role key.

## Current project

Use the existing Supabase project in the **Agentic-Angels & AMOS** organization:

- Project reference: `gmzssowawzwctrwpeohq`
- Region: Tokyo (`ap-northeast-1`)
- Project dashboard: https://supabase.com/dashboard/project/gmzssowawzwctrwpeohq

Do not create a second Supabase project for this pilot.

## Important limits

The code is prepared, but the secure service is not live until the database migration has deployed, the browser-safe publishable key has been added to `config.js`, and mentor/student accounts and profiles have been provisioned and tested. GitHub Pages is static hosting; it cannot securely store submissions or run private server code. Keep student data minimal and maintain parent/guardian oversight.

## Setup sequence

The GitHub integration applies new migration files from `supabase/migrations/` when changes reach the configured production branch. The integration is configured for `main` and the repository root (`.`) as its working directory. Supabase documents that production deploys apply new migrations. See [GitHub integration documentation](https://supabase.com/docs/guides/deployment/branching/github-integration).

1. In the existing Supabase project, check the GitHub integration's deployment status and logs. Confirm that `20261213000100_amos_initial_schema.sql` completed successfully before continuing. Do not also run the same schema manually in SQL Editor, as that can create migration-history drift.

   For a faster, read-only database check, open **SQL Editor**, paste the contents of [`supabase/verify_amos_deployment.sql`](supabase/verify_amos_deployment.sql), and run it. It reports whether the three tables, RLS, policies, mentor helper and published Mission 001 exist, and checks the migration history when that history table is visible. This verification query makes no database changes.
2. Open **Project Settings → API Keys**. Copy the **publishable key**. The project URL is already configured in `config.js` as `https://gmzssowawzwctrwpeohq.supabase.co`. Do not copy a secret key.
3. Replace `PASTE_SUPABASE_PUBLISHABLE_KEY` in `config.js` with the publishable key, then commit. This key is designed to be public in browser code; database RLS protects student records. Do not add a service-role or `sb_secret_` key.
4. In Supabase **Authentication → Users**, create the mentor account and the student account. Do not enable open public sign-ups. Use parent/guardian-approved contact details and account arrangements for the minor student.
5. For each created user, copy the user's UUID from the Users page. In **SQL Editor**, run the two statements below using the real UUIDs and suitable display names:
   ```sql
   insert into public.profiles (user_id, display_name, role)
   values ('MENTOR-USER-UUID', 'AMOS Mentor', 'mentor');

   insert into public.profiles (user_id, display_name, role)
   values ('STUDENT-USER-UUID', 'Student', 'student');
   ```
   Never give the student the mentor account. Never let a student choose their own role.
6. Wait for GitHub Pages to publish, then open:
   https://richardanthonyspencer-ui.github.io/amos-learning-hub/app.html
7. Test with the mentor account and student account separately:
   - Student: submit a test response; confirm it appears in the student's own submission list.
   - Mentor: confirm the submission appears in the mentor inbox; write feedback and save.
   - Student: sign back in and confirm the feedback is visible.
   - Student must not be able to see other students' submissions or access mentor controls.

## Security design

- No public self-registration or role selection.
- Profile rows are readable only by their owner or a mentor.
- Students can insert submissions only for their own authenticated user ID.
- Students cannot set mentor feedback, review status, reviewer identity or review timestamp when submitting.
- Students can read only their own submissions.
- Only a mentor can read all submissions or update feedback.
- No delete permission is granted to browser users.
- RLS is enforced by Postgres, not merely by hiding buttons in the page.

This is a small pilot system, not a certified school information system. Do not collect passwords, addresses, private account details, sensitive information, or third-party information in mission answers. Keep parent/guardian oversight and agree retention/deletion arrangements before using real student records.

## Troubleshooting

- **"This account has no AMOS role assigned"**: create its row in `public.profiles` with the correct UUID and role.
- **Sign-in fails**: check the account exists, password is correct, and the project URL/key are copied correctly.
- **Submissions fail**: confirm the migration completed and the signed-in user has a profile row.
- **App says not configured**: check that `config.js` contains the publishable key and no placeholder remains.

## Official security references

- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)
- [Supabase pricing](https://supabase.com/pricing)
