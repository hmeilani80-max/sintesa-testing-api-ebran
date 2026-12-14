-- Normalize legacy generic Situasi policies to canonical policy names.
-- Access semantics remain ALL TO authenticated USING/WITH CHECK (true).
-- Supports both the audited production drift state and an already-canonical
-- clean install. This migration never changes grants, rows, or RLS enablement.

BEGIN;

DO $$
DECLARE
  generic_tables text[] := ARRAY[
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
  canonical_tables text[] := ARRAY[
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
  actual_generic_tables text[];
  generic_count integer;
  canonical_count integer;
  expected_canonical_count integer;
  table_name text;
BEGIN
  SELECT count(*), array_agg(tablename ORDER BY tablename)
    INTO generic_count, actual_generic_tables
  FROM pg_policies
  WHERE schemaname = 'public'
    AND policyname = 'situasi_authenticated_access';

  IF generic_count NOT IN (0, 14) THEN
    RAISE EXCEPTION
      'Unexpected number of legacy Situasi generic policies: % (expected 0 or 14)',
      generic_count;
  END IF;

  IF generic_count = 14 AND actual_generic_tables IS DISTINCT FROM generic_tables THEN
    RAISE EXCEPTION
      'Unexpected legacy Situasi policy tables: %; expected the exact audited 14-table set',
      actual_generic_tables;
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
      'Legacy Situasi policy definition differs from the audited authenticated ALL contract';
  END IF;

  SELECT count(*) INTO canonical_count
  FROM pg_policies
  WHERE schemaname = 'public'
    AND tablename = ANY(canonical_tables)
    AND policyname = tablename || '_authenticated_all'
    AND permissive = 'PERMISSIVE'
    AND cmd = 'ALL'
    AND cardinality(roles) = 1
    AND 'authenticated' = ANY(roles)
    AND qual = 'true'
    AND with_check = 'true';

  IF generic_count = 14 THEN
    -- Production drift: 12 canonical policies remain as duplicates, while
    -- the two topic policies were replaced by generic names.
    expected_canonical_count := 12;
  ELSE
    -- Fresh/canonical install: all 14 canonical policies already exist.
    expected_canonical_count := 14;
  END IF;

  IF canonical_count <> expected_canonical_count THEN
    RAISE EXCEPTION
      'Unexpected canonical Situasi policy set: found %, expected % for generic-policy state %',
      canonical_count, expected_canonical_count, generic_count;
  END IF;

  -- Reject same-named policies with an incompatible table or definition.
  IF EXISTS (
    SELECT 1
    FROM pg_policies
    WHERE schemaname = 'public'
      AND policyname = ANY(ARRAY[
        'situasi_account_profiles_authenticated_all',
        'situasi_account_relations_authenticated_all',
        'situasi_account_uploads_authenticated_all',
        'situasi_actors_authenticated_all',
        'situasi_clusters_authenticated_all',
        'situasi_comments_authenticated_all',
        'situasi_manipulation_contents_authenticated_all',
        'situasi_manipulation_patterns_authenticated_all',
        'situasi_narratives_authenticated_all',
        'situasi_region_metrics_authenticated_all',
        'situasi_sentiment_metrics_authenticated_all',
        'situasi_topic_monitoring_authenticated_all',
        'situasi_topics_authenticated_all',
        'situasi_trend_points_authenticated_all'
      ])
      AND NOT (
        tablename = replace(policyname, '_authenticated_all', '')
        AND permissive = 'PERMISSIVE'
        AND cmd = 'ALL'
        AND cardinality(roles) = 1
        AND 'authenticated' = ANY(roles)
        AND qual = 'true'
        AND with_check = 'true'
      )
  ) THEN
    RAISE EXCEPTION
      'A canonical Situasi policy name exists with an unexpected table or definition';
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

  IF generic_count = 14 THEN
    -- Create replacements before dropping the two generic policies.
    CREATE POLICY situasi_topic_monitoring_authenticated_all
      ON public.situasi_topic_monitoring
      FOR ALL TO authenticated
      USING (true) WITH CHECK (true);

    CREATE POLICY situasi_topics_authenticated_all
      ON public.situasi_topics
      FOR ALL TO authenticated
      USING (true) WITH CHECK (true);

    FOREACH table_name IN ARRAY generic_tables LOOP
      EXECUTE format(
        'DROP POLICY situasi_authenticated_access ON public.%I',
        table_name
      );
    END LOOP;
  END IF;
  -- generic_count = 0 is the clean-install no-op path.
END;
$$;

DO $$
DECLARE
  public_policy_count integer;
  generic_policy_count integer;
BEGIN
  SELECT count(*) INTO public_policy_count
  FROM pg_policies
  WHERE schemaname = 'public';

  SELECT count(*) INTO generic_policy_count
  FROM pg_policies
  WHERE schemaname = 'public'
    AND policyname = 'situasi_authenticated_access';

  IF generic_policy_count <> 0 OR public_policy_count <> 59 THEN
    RAISE EXCEPTION
      'Policy normalization postcondition failed: public policies %, generic leftovers % (expected 59 and 0)',
      public_policy_count, generic_policy_count;
  END IF;
END;
$$;

COMMIT;
