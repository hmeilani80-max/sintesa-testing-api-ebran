-- Catalog contract for the production Situasi policy normalization.
-- Run after canonical baseline ledger adoption and the policy normalization migration.
BEGIN;
SELECT plan(6);

SELECT ok(
  (SELECT count(*) = 59 FROM pg_policies WHERE schemaname = 'public'),
  'Public schema has exactly the 59 canonical policies'
);

SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND policyname = 'situasi_authenticated_access'
  ),
  'No legacy generic Situasi policy remains'
);

SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'situasi_topic_monitoring'
      AND policyname = 'situasi_topic_monitoring_authenticated_all'
      AND permissive = 'PERMISSIVE'
      AND cmd = 'ALL'
      AND cardinality(roles) = 1
      AND 'authenticated' = ANY(roles)
      AND qual = 'true'
      AND with_check = 'true'
  ),
  'Topic monitoring has the canonical authenticated ALL policy'
);

SELECT ok(
  EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'situasi_topics'
      AND policyname = 'situasi_topics_authenticated_all'
      AND permissive = 'PERMISSIVE'
      AND cmd = 'ALL'
      AND cardinality(roles) = 1
      AND 'authenticated' = ANY(roles)
      AND qual = 'true'
      AND with_check = 'true'
  ),
  'Topics has the canonical authenticated ALL policy'
);

SELECT ok(
  (SELECT count(*) = 39
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public'
     AND c.relkind IN ('r', 'p')
     AND c.relrowsecurity),
  'All 39 public tables retain row-level security'
);

SELECT ok(
  (SELECT count(*) = 2
   FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public'
     AND c.relname IN ('situasi_topic_monitoring', 'situasi_topics')
     AND c.relkind IN ('r', 'p')
     AND c.relrowsecurity),
  'Both normalized topic tables retain RLS'
);

SELECT * FROM finish();
ROLLBACK;
