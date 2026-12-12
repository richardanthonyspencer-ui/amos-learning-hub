# AMOS Agentic Angels Learning Hub

A no-cost pilot learning platform for the AMOS cybersecurity and AI programme.

## What is included

- Public welcome page and learning areas.
- Mission 001: Know Your Mind assessment, with a local text-file download.
- `app.html`: authenticated student and mentor workspace.
- Student mission submission and personal submission history.
- Mentor inbox with review and feedback.
- `supabase/migrations/20261213000100_amos_initial_schema.sql`: initial database migration, role-aware Row Level Security (RLS), restricted mentor update grants and Mission 001 seed data.
- `supabase/schema.sql`: readable reference copy of the schema.
- `SETUP.md`: setup and test instructions.

## Current deployment state

The public website is hosted as a static GitHub Pages site:

https://richardanthonyspencer-ui.github.io/amos-learning-hub/

The secure portal code and initial migration are committed. The Supabase GitHub integration is enabled for `main`; the database deployment still needs to be verified in Supabase's deployment status. The portal is not operational until the project URL and publishable key are configured, mentor/student accounts and roles are provisioned, and both access paths are tested.

## Privacy and security

- The GitHub repository is public. Never commit student submissions, private mentor notes, credentials, database passwords, or service-role/secret keys.
- The browser app uses only the Supabase publishable key. It must never contain a service-role or secret key.
- Database access is controlled by Supabase Auth and Postgres Row Level Security policies.
- Student accounts can submit only their own work and read only their own submissions.
- Mentor accounts can review submissions and write feedback.
- Public self-registration and role selection are not provided. Accounts and roles are provisioned by the administrator.
- Keep student data minimal. Do not collect passwords, addresses, private account details, sensitive personal information, or information about third parties.

This is a small pilot, not a certified school information system. Because the learner is a minor, keep parent/guardian oversight and review retention/deletion arrangements before using real student records.

## Setup

Follow [SETUP.md](SETUP.md) in order. The connected Supabase GitHub integration deploys new files in `supabase/migrations/` from `main`; verify the deployment succeeds before configuring the app, provisioning accounts and assigning roles.

## Hosting

GitHub Pages serves static files. It does not run private server-side code or provide a database. Supabase supplies authentication and the database; its Row Level Security policies protect submissions.

## Cost and operating limits

Supabase currently lists a Free plan with 500 MB database storage. Free projects pause after one week of inactivity and do not include automatic backups. Keep manual exports of important records and check current pricing/limits before relying on the service.

- [Supabase pricing](https://supabase.com/pricing)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [GitHub Pages documentation](https://docs.github.com/en/pages)
