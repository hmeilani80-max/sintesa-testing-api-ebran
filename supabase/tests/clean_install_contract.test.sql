-- Clean-install contract for the Sintesa public schema.
-- Executed only against the disposable Supabase database in GitHub Actions.
-- This file performs assertions only; it does not insert, update, or delete data.

DO $$
DECLARE
  expected_tables text[] := ARRAY[
    'app_state',
    'production_approval_events',
    'production_item_versions',
    'production_items',
    'production_prompt_templates',
    'production_snapshot_imports',
    'situasi_account_profiles',
    'situasi_account_relations',
    'situasi_account_uploads',
    'situasi_actors',
    'situasi_apify_ingestion_runs',
    'situasi_apify_items',
    'situasi_clusters',
    'situasi_comments',
    'situasi_ews',
    'situasi_ews_history',
    'situasi_manipulation_contents',
    'situasi_manipulation_patterns',
    'situasi_narratives',
    'situasi_observations',
    'situasi_region_metrics',
    'situasi_risk_profiles',
    'situasi_rss_ingestion_runs',
    'situasi_sentiment_metrics',
    'situasi_system_findings',
    'situasi_topic_monitoring',
    'situasi_topics',
    'situasi_trend_points',
    'social_campaign_approvals',
    'social_campaign_history',
    'social_campaign_posts',
    'social_campaign_targets',
    'social_campaigns',
    'strategi_action_handoffs',
    'strategi_approval_events',
    'strategi_archives',
    'strategi_evidence_sources',
    'strategi_strategies',
    'strategi_strategy_versions'
  ];
  missing_tables text[];
  tables_without_rls text[];
  public_table_count integer;
  risk_check text;
BEGIN
  SELECT array_agg(t)
    INTO missing_tables
  FROM unnest(expected_tables) AS t
  WHERE to_regclass(format('public.%I', t)) IS NULL;

  IF missing_tables IS NOT NULL THEN
    RAISE EXCEPTION 'Clean-install schema is missing public tables: %', missing_tables;
  END IF;

  SELECT count(*) INTO public_table_count
  FROM pg_class c
  JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p');

  IF public_table_count <> cardinality(expected_tables) THEN
    RAISE EXCEPTION 'Expected exactly % public tables, found %',
      cardinality(expected_tables), public_table_count;
  END IF;

  SELECT array_agg(t)
    INTO tables_without_rls
  FROM unnest(expected_tables) AS t
  JOIN pg_class c ON c.oid = to_regclass(format('public.%I', t))
  WHERE NOT c.relrowsecurity;

  IF tables_without_rls IS NOT NULL THEN
    RAISE EXCEPTION 'RLS is disabled on public tables: %', tables_without_rls;
  END IF;

  SELECT pg_get_constraintdef(c.oid)
    INTO risk_check
  FROM pg_constraint c
  WHERE c.conrelid = 'public.situasi_system_findings'::regclass
    AND c.conname = 'situasi_system_findings_risk_check';

  IF risk_check IS NULL OR position('Kritis' IN risk_check) = 0 THEN
    RAISE EXCEPTION 'situasi_system_findings risk CHECK must include Kritis; got %', risk_check;
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.situasi_system_findings
    WHERE slug = 'demonstrasi-nasional'
  ) OR EXISTS (
    SELECT 1 FROM public.situasi_ews
    WHERE slug = 'demonstrasi-nasional'
  ) OR EXISTS (
    SELECT 1 FROM public.situasi_risk_profiles
    WHERE topic_slug = 'demonstrasi-nasional'
  ) THEN
    RAISE EXCEPTION 'Known illustrative demo record demonstrasi-nasional must not be seeded';
  END IF;

  IF to_regprocedure('public.production_save_item(jsonb)') IS NULL THEN
    RAISE EXCEPTION 'Required RPC public.production_save_item(jsonb) is missing';
  END IF;

  IF to_regprocedure('public.persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb)') IS NULL THEN
    RAISE EXCEPTION 'Required RPC public.persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) is missing';
  END IF;
END
$$;
