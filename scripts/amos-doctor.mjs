#!/usr/bin/env node
/**
 * AMOS Doctor: dependency-free repository safety and readiness checks.
 * Run: node scripts/amos-doctor.mjs
 */
import { readFileSync, existsSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';

const failures = [];
const notices = [];
const pass = message => console.log('PASS  ' + message);
const fail = message => failures.push(message);
const note = message => notices.push(message);
const read = path => {
  if (!existsSync(path)) { fail('Missing required file: ' + path); return ''; }
  return readFileSync(path, 'utf8');
};

const app = read('app.html');
const config = read('config.js');
const home = read('index.html');
const migration = read('supabase/migrations/20261213000100_amos_initial_schema.sql');
const setup = read('SETUP.md');

if (config.includes('https://gmzssowawzwctrwpeohq.supabase.co')) pass('Supabase project URL is configured in config.js.');
else fail('Supabase project URL is missing from config.js.');

if (/PASTE_SUPABASE_PUBLISHABLE_KEY/.test(config)) note('Private portal is not live-ready: add the Supabase publishable key (sb_publishable_... or legacy anon key) to config.js.');
else if (/publishableKey\s*:\s*['"][^'"]{30,}['"]/.test(config)) pass('Browser-safe Supabase key is populated in config.js.');
else fail('Could not identify a browser-safe Supabase publishable key in config.js.');

if (/publishableKey\\s*:\\s*['\"][^'\"]*(?:service_role|sb_secret_)/i.test(config)) fail('A privileged Supabase secret appears in browser configuration. Remove it immediately.');
else pass('No service-role or Supabase secret key found in browser code.');

for (const table of ['profiles','missions','submissions']) {
  if (new RegExp('alter table public\\.' + table + ' enable row level security', 'i').test(migration)) pass('RLS enabled for ' + table + '.');
  else fail('RLS enablement missing for ' + table + '.');
}
for (const pattern of [
  /student_id\s*=\s*\(select auth\.uid\(\)\)/i,
  /private\.is_mentor\(\)/i,
  /grant update \(status, mentor_feedback, reviewed_at, reviewed_by\)/i,
  /status\s*=\s*'submitted'/i,
  /published\s*=\s*true/i
]) {
  if (pattern.test(migration)) pass('Migration contains required student/mentor access control: ' + pattern);
  else fail('Migration is missing required access-control rule: ' + pattern);
}
if (migration.includes('create policy "student submits own work without mentor fields"') && migration.includes('for insert to authenticated')) pass('Student submission policy is present.');
else fail('Student submission insert policy is missing.');

if (/mission-001/.test(migration) && /Know Your Mind/.test(migration)) pass('Mission 001 is seeded.');
else fail('Mission 001 seed is missing.');

if (/Submit Mission 001 privately/.test(app)) pass('Student submission workflow exists.');
else fail('Student submission workflow missing.');
if (/mentor_feedback/.test(app) && /Save feedback/.test(app)) pass('Mentor feedback workflow exists.');
else fail('Mentor feedback workflow missing.');
if (/download/i.test(home) && /AMOS-Mission-001-Assessment\.txt/.test(home)) pass('Public assessment download is present.');
else note('Could not confirm the public assessment download by its expected filename.');

if (app) {
  const match = app.match(/<script type="module">([\s\S]*?)<\/script>/i);
  if (!match) fail('Private portal module script not found.');
  else {
    writeFileSync('/tmp/amos-app-doctor.mjs', match[1]);
    const result = spawnSync(process.execPath, ['--check', '/tmp/amos-app-doctor.mjs'], { encoding: 'utf8' });
    if (result.status === 0) pass('Private portal JavaScript syntax is valid.');
    else fail('Private portal JavaScript syntax check failed: ' + (result.stderr || result.stdout));
  }
}

if (setup && /publishable key/i.test(setup)) pass('Setup guide explains publishable-key configuration.');
else note('Setup guide should explain the publishable-key configuration.');

for (const message of notices) console.log('NOTICE ' + message);
for (const message of failures) console.error('FAIL  ' + message);
console.log('\nAMOS Doctor: ' + (failures.length ? failures.length + ' failure(s)' : 'all mandatory checks passed') + ', ' + notices.length + ' notice(s).');
if (failures.length) process.exit(1);
