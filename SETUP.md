# AMOS secure portal: setup guide

## What has been built

- `app.html`: sign-in page, student Mission 001 submission form, student submission history, mentor inbox and feedback.
- `supabase/migrations/20261213000100_amos_initial_schema.sql`: initial database migration, database tables, role-aware Row Level Security (RLS), restricted mentor update grants and Mission 001 seed record.
- `supabase/schema.sql`: readable reference copy of the schema.
- `index.html`: public AMOS welcome page and downloadable assessment remain available.

The browser app uses only a Supabase publishable key. It must never contain a Supabase secret/service-role key.

## Important limits

The code is prepared, but the secure service is **not live until you create and configure a Supabase project**. GitHub Pages is static hosting; it cannot securely store submissions or run private server code. Supabase Free currently includes a 500 MB database and 50,000 monthly active users, but free projects pause after one week of inactivity and do not include automatic backups. Keep a manual export of important work. See [Supabase pricing](https://supabase.com/pricing) and [free-plan backup policy](https://supabase.com/kb/faqs/platform/free-plan-backups).

## Setup sequence

The GitHub integration applies new migration files from `supabase/migrations/` when changes reach the configured production branch. Supabase documents that the working directory is `.` when the `supabase/` folder is at the repository root, and that production deploys apply new migrations. See [GitHub integration documentation](https://supabase.com/docs/guides/deployment/branching/github-integration).

1. Create a Supabase account and a new project at https://supabase.com/dashboard. Choose the Free plan. Use a strong unique database password and store it in your password manager. Do not send it in chat.
2. The GitHub integration is configured to deploy from `main` with the repository root (`.`) as its working directory. The initial migration is committed at `supabase/migrations/20261213000100_amos_initial_schema.sql`. In the Supabase dashboard, check the GitHub integration's deployment status and logs. Confirm the migration step succeeds before continuing. Do not also run the same schema manually in SQL Editor, as that can create migration-history drift.
3. Open **Project Settings → API** (or the API Keys page). Copy the **Project URL** and the **publishable key**. Do not copy a secret key.
4. Edit `app.html` in this repository. Replace:
   - `PASTE_SUPABASE_PROJECT_URL` with the Project URL.
   - `PASTE_SUPABASE_PUBLISHABLE_KEY` with the publishable key.
   Commit the change. These two browser values are expected to be visible; RLS is what protects the data.
5. In Supabase **Authentication → Users**, create the mentor account and the student account. Do not enable open public sign-ups. Use the relevant email addresses and strong unique passwords. Because the student is a minor, use the parent/guardian-approved account and contact method.
6. For each created user, copy the user's UUID from the Users page. In **SQL Editor**, run the two statements below using the real UUIDs and suitable display names:
   ```sql
   insert into public.profiles (user_id, display_name, role)
   values ('MENTOR-USER-UUID', 'AMOS Mentor', 'mentor');

   insert into public.profiles (user_id, display_name, role)
   values ('STUDENT-USER-UUID', 'Student', 'student');
   ```
   Never give the student the mentor account. Never let a student choose their own role.
7. Wait for GitHub Pages to publish, then open:
   https://richardanthonyspencer-ui.github.io/amos-learning-hub/app.html
8. Test with the mentor account and student account separately:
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

This is a small pilot system, not a certified school information system. Keep personal data minimal. Do not collect passwords, addresses, private account details, sensitive information, or third-party information in mission answers. For a minor, keep parent/guardian oversight and review retention/deletion arrangements before using it for real student records.

## Troubleshooting

- **"This account has no AMOS role assigned"**: create its row in `public.profiles` with the correct UUID and role.
- **Sign-in fails**: check the account exists, password is correct, and the project URL/key are copied correctly.
- **Submissions fail**: confirm the SQL schema ran successfully and the signed-in user has a profile row.
- **Mentor sees no submissions**: confirm the mentor profile has role `mentor` and the SQL policies are installed.
- **App says not configured**: check both placeholders in `app.html` have been replaced.

## Official security references

- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [Supabase API keys](https://supabase.com/docs/guides/getting-started/api-keys)
- [Supabase free pricing](https://supabase.com/pricing)
