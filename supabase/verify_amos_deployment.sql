-- AMOS deployment verification (READ ONLY)
-- Run in the existing Supabase project's SQL Editor.
-- This query does not create, alter, or delete anything.

with expected_tables(table_name) as (
  values ('profiles'), ('missions'), ('submissions')
),
table_checks as (
  select
    'table: public.' || e.table_name as check_name,
    case when c.oid is not null then 'PASS' else 'FAIL' end as result,
    case when c.oid is not null then 'Table exists' else 'Table is missing' end as details
  from expected_tables e
  left join pg_class c
    on c.relnamespace = 'public'::regnamespace
   and c.relname = e.table_name
   and c.relkind = 'r'
),
rls_checks as (
  select
    'RLS: public.' || e.table_name as check_name,
    case when coalesce(c.relrowsecurity, false) then 'PASS' else 'FAIL' end as result,
    case when coalesce(c.relrowsecurity, false) then 'Row Level Security enabled' else 'RLS disabled or table missing' end as details
  from expected_tables e
  left join pg_class c
    on c.relnamespace = 'public'::regnamespace
   and c.relname = e.table_name
   and c.relkind = 'r'
),
policy_checks as (
  select
    'policies: public.' || e.table_name as check_name,
    case when count(p.policyname) > 0 then 'PASS' else 'FAIL' end as result,
    count(p.policyname)::text || ' policy/policies found' as details
  from expected_tables e
  left join pg_policies p
    on p.schemaname = 'public'
   and p.tablename = e.table_name
  group by e.table_name
),
function_check as (
  select
    'function: private.is_mentor()' as check_name,
    case when to_regprocedure('private.is_mentor()') is not null then 'PASS' else 'FAIL' end as result,
    case when to_regprocedure('private.is_mentor()') is not null then 'Mentor role helper exists' else 'Mentor role helper is missing' end as details
),
mission_check as (
  select
    'seed: mission-001' as check_name,
    case when exists (select 1 from public.missions where slug = 'mission-001' and published = true) then 'PASS' else 'FAIL' end as result,
    case when exists (select 1 from public.missions where slug = 'mission-001' and published = true) then 'Mission 001 exists and is published' else 'Mission 001 is missing or unpublished' end as details
),
migration_check as (
  select
    'migration: 20261213000100' as check_name,
    case
      when to_regclass('supabase_migrations.schema_migrations') is null then 'UNKNOWN'
      when exists (
        select 1 from supabase_migrations.schema_migrations
        where version = '20261213000100'
      ) then 'PASS'
      else 'FAIL'
    end as result,
    case
      when to_regclass('supabase_migrations.schema_migrations') is null then 'Migration history table is unavailable in this project context; inspect Supabase migration/deployment history'
      when exists (
        select 1 from supabase_migrations.schema_migrations
        where version = '20261213000100'
      ) then 'Initial AMOS migration is recorded as applied'
      else 'Initial AMOS migration is not recorded as applied'
    end as details
)
select check_name, result, details from table_checks
union all select check_name, result, details from rls_checks
union all select check_name, result, details from policy_checks
union all select check_name, result, details from function_check
union all select check_name, result, details from mission_check
union all select check_name, result, details from migration_check
order by check_name;
