-- Catalog contract for the Situasi policy normalization.
-- Runs after all forward migrations; Arsip adds its own non-Situasi policy.
BEGIN;
SELECT plan(7);

SELECT ok(
  (SELECT count(*) = 27
   FROM pg_policies
   WHERE schemaname = 'public'
     AND left(tablename, 8) = 'situasi_'),
  'Situasi retains 22 canonical policies plus 5 prompt governance and extraction policies'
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
  (SELECT count(*) = 14
   FROM pg_policies
   WHERE schemaname = 'public'
     AND tablename = ANY(ARRAY[
       'situasi_account_profiles',
       'situasi_account_relations',
       'situasi_account_uploads',
       'situasi_actors',
       'situasi_clusters',
       'situasi_comments',
       'situasi_manipulation_contents',
       'situasi_manipulation_patterns',
       'situasi_narratives',
       'situasi_region_metrics',
       'situasi_sentiment_metrics',
       'situasi_topic_monitoring',
       'situasi_topics',
       'situasi_trend_points'
     ])
     AND policyname = tablename || '_authenticated_all'
     AND permissive = 'PERMISSIVE'
     AND cmd = 'ALL'
     AND cardinality(roles) = 1
     AND 'authenticated' = ANY(roles)
     AND qual = 'true'
     AND with_check = 'true'),
  'All 14 Situasi tables have their canonical authenticated ALL policy'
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
  NOT EXISTS (
    SELECT 1
    FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relkind IN ('r', 'p')
      AND NOT c.relrowsecurity
  ),
  'Every public application table retains row-level security'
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
