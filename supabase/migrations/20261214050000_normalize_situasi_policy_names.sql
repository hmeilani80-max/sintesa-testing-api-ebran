-- Normalize legacy generic Situasi policies to canonical policy names.
-- Access semantics are intentionally unchanged: ALL TO authenticated USING/WITH CHECK (true).
-- Apply only after the canonical baseline has been adopted in the production ledger.
-- This migration does not alter grants, table data, or RLS enablement.

BEGIN;

DO $$
DECLARE
  expected_tables text[] := ARRAY[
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
  ];
  actual_tables text[];
  generic_count integer;
BEGIN
  -- Fail closed unless the exact, audited legacy policy set is present.
  SELECT count(*), array_agg(tablename ORDER BY tablename)
    INTO generic_count, actual_tables
  FROM pg_policies
  WHERE schemaname = 'public'
    AND policyname = 'situasi_authenticated_access';

  IF generic_count <> 14 OR actual_tables IS DISTINCT FROM expected_tables THEN
    RAISE EXCEPTION
      'Unexpected legacy Situasi policy set (count %, tables %); expected exactly 14 audited policies',
      generic_count, actual_tables;
  END IF;

  IF EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND policyname = 'situasi_authenticated_access'
      AND (
        permissive <> 'PERMISSIVE'
        OR cmd <> 'ALL'
        OR cardinality(roles) <> 1
        OR NOT ('authenticated' = ANY(roles))
        OR qual IS DISTINCT FROM 'true'
        OR with_check IS DISTINCT FROM 'true'
      )
  ) THEN
    RAISE EXCEPTION
      'Legacy Situasi policy definition differs from the audited permissive authenticated-all contract';
  END IF;

  -- If either canonical policy already exists, it must match the exact target.
  IF EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND policyname = 'situasi_topic_monitoring_authenticated_all'
      AND (
        tablename <> 'situasi_topic_monitoring'
        OR permissive <> 'PERMISSIVE'
        OR cmd <> 'ALL'
        OR cardinality(roles) <> 1
        OR NOT ('authenticated' = ANY(roles))
        OR qual IS DISTINCT FROM 'true'
        OR with_check IS DISTINCT FROM 'true'
      )
  ) OR EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND policyname = 'situasi_topics_authenticated_all'
      AND (
        tablename <> 'situasi_topics'
        OR permissive <> 'PERMISSIVE'
        OR cmd <> 'ALL'
        OR cardinality(roles) <> 1
        OR NOT ('authenticated' = ANY(roles))
        OR qual IS DISTINCT FROM 'true'
        OR with_check IS DISTINCT FROM 'true'
      )
  ) THEN
    RAISE EXCEPTION
      'A canonical Situasi policy name already exists with an unexpected definition';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'situasi_topic_monitoring'
      AND c.relkind IN ('r', 'p')
      AND c.relrowsecurity
  ) OR NOT EXISTS (
    SELECT 1 FROM pg_class c
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'situasi_topics'
      AND c.relkind IN ('r', 'p')
      AND c.relrowsecurity
  ) THEN
    RAISE EXCEPTION
      'Expected Situasi topic tables with RLS enabled before policy normalization';
  END IF;
END;
$$;

-- Install the two canonical replacements before removing the generic policies.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'situasi_topic_monitoring'
      AND policyname = 'situasi_topic_monitoring_authenticated_all'
  ) THEN
    CREATE POLICY situasi_topic_monitoring_authenticated_all
      ON public.situasi_topic_monitoring
      FOR ALL TO authenticated
      USING (true) WITH CHECK (true);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename = 'situasi_topics'
      AND policyname = 'situasi_topics_authenticated_all'
  ) THEN
    CREATE POLICY situasi_topics_authenticated_all
      ON public.situasi_topics
      FOR ALL TO authenticated
      USING (true) WITH CHECK (true);
  END IF;
END;
$$;

-- Drop only the 14 explicitly audited generic policies.
DROP POLICY situasi_authenticated_access ON public.situasi_account_profiles;
DROP POLICY situasi_authenticated_access ON public.situasi_account_relations;
DROP POLICY situasi_authenticated_access ON public.situasi_account_uploads;
DROP POLICY situasi_authenticated_access ON public.situasi_actors;
DROP POLICY situasi_authenticated_access ON public.situasi_clusters;
DROP POLICY situasi_authenticated_access ON public.situasi_comments;
DROP POLICY situasi_authenticated_access ON public.situasi_manipulation_contents;
DROP POLICY situasi_authenticated_access ON public.situasi_manipulation_patterns;
DROP POLICY situasi_authenticated_access ON public.situasi_narratives;
DROP POLICY situasi_authenticated_access ON public.situasi_region_metrics;
DROP POLICY situasi_authenticated_access ON public.situasi_sentiment_metrics;
DROP POLICY situasi_authenticated_access ON public.situasi_topic_monitoring;
DROP POLICY situasi_authenticated_access ON public.situasi_topics;
DROP POLICY situasi_authenticated_access ON public.situasi_trend_points;

DO $$
DECLARE
  remaining_policies integer;
  remaining_generic integer;
BEGIN
  SELECT count(*) INTO remaining_policies
  FROM pg_policies
  WHERE schemaname = 'public';

  SELECT count(*) INTO remaining_generic
  FROM pg_policies
  WHERE schemaname = 'public'
    AND policyname = 'situasi_authenticated_access';

  IF remaining_generic <> 0 OR remaining_policies <> 59 THEN
    RAISE EXCEPTION
      'Policy normalization postcondition failed: public policies %, generic leftovers % (expected 59 and 0)',
      remaining_policies, remaining_generic;
  END IF;
END;
$$;

COMMIT;
