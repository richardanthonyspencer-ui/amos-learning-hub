# AMOS Agentic Angels Learning Hub

A no-cost pilot learning platform for the AMOS cybersecurity and AI programme.

## What is included
- `cybersecurity-course.html`: free Cybersecurity course (AAU-CYB-001) with 12 independent topic modules, lessons, safe practice activities, knowledge checks and local progress tracking.

- Public welcome page and learning areas.
- Mission 001: Know Your Mind assessment, with a local text-file download.
- `app.html`: authenticated student and mentor workspace.
- Student mission submission and personal submission history.
- Mentor inbox with review and feedback.
- `supabase/migrations/20261213000100_amos_initial_schema.sql`: initial database migration, role-aware Row Level Security (RLS), restricted mentor update grants and Mission 001 seed data.
- `supabase/schema.sql`: readable reference copy of the schema.
- `SETUP.md`: setup and test instructions.
- `scripts/amos-doctor.mjs`: dependency-free readiness and security checker for the repository and portal code.
- `.github/workflows/amos-health-check.yml`: automated checks on relevant pushes and daily.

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

## Automated project checks

Run the local checker with Node.js 20 or later:

```bash
node scripts/amos-doctor.mjs
```

It checks required files, browser-key safety, RLS and mentor/student policy markers, Mission 001, student submission and mentor feedback code, and JavaScript syntax. A missing publishable key is reported as a readiness notice, not hidden as a passing configuration. GitHub Actions runs the checker automatically and also checks the live public site and Supabase API endpoint. API reachability does not prove that database migrations have been applied; confirm migration status in Supabase before handling real student submissions.

## Hosting

GitHub Pages serves static files. It does not run private server-side code or provide a database. Supabase supplies authentication and the database; its Row Level Security policies protect submissions.

## Cost and operating limits

Supabase currently lists a Free plan with 500 MB database storage. Free projects pause after one week of inactivity and do not include automatic backups. Keep manual exports of important records and check current pricing/limits before relying on the service.

- [Supabase pricing](https://supabase.com/pricing)
- [Supabase Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security)
- [GitHub Pages documentation](https://docs.github.com/en/pages)

## Cybersecurity course

The first Agentic Angels University course is available at:

https://richardanthonyspencer-ui.github.io/amos-learning-hub/cybersecurity-course.html

It contains 12 independent topics, self-check quizzes, safe practical activities and a final small-organisation security improvement project. Learning progress is stored in the learner's browser only. It is not an accredited qualification or verified professional certification. OER Commons materials are linked at source; check each item's licence before copying, adapting or redistributing it.


## Student Portal

Students register through `app.html`; mentors administer enrolments, student records and progress. Age ranges are stored instead of full dates of birth. See [SETUP.md](SETUP.md) for the student workflow and safety notes.
