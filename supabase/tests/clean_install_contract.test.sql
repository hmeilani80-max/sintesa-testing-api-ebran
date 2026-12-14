-- Clean-install contract for the Sintesa public schema.
-- Runs only against the disposable Supabase database in CI.
-- Assertions only: no application data is inserted, updated, or deleted.

BEGIN;
SELECT plan(77);

SELECT ok(to_regclass('public.app_state') IS NOT NULL, 'app_state exists');
SELECT ok(to_regclass('public.production_approval_events') IS NOT NULL, 'production_approval_events exists');
SELECT ok(to_regclass('public.production_item_versions') IS NOT NULL, 'production_item_versions exists');
SELECT ok(to_regclass('public.production_items') IS NOT NULL, 'production_items exists');
SELECT ok(to_regclass('public.production_prompt_templates') IS NOT NULL, 'production_prompt_templates exists');
SELECT ok(to_regclass('public.production_snapshot_imports') IS NOT NULL, 'production_snapshot_imports exists');
SELECT ok(to_regclass('public.situasi_account_profiles') IS NOT NULL, 'situasi_account_profiles exists');
SELECT ok(to_regclass('public.situasi_account_relations') IS NOT NULL, 'situasi_account_relations exists');
SELECT ok(to_regclass('public.situasi_account_uploads') IS NOT NULL, 'situasi_account_uploads exists');
SELECT ok(to_regclass('public.situasi_actors') IS NOT NULL, 'situasi_actors exists');
SELECT ok(to_regclass('public.situasi_apify_ingestion_runs') IS NOT NULL, 'situasi_apify_ingestion_runs exists');
SELECT ok(to_regclass('public.situasi_apify_items') IS NOT NULL, 'situasi_apify_items exists');
SELECT ok(to_regclass('public.situasi_ai_extractions') IS NOT NULL, 'situasi_ai_extractions exists');
SELECT ok(to_regclass('public.situasi_clusters') IS NOT NULL, 'situasi_clusters exists');
SELECT ok(to_regclass('public.situasi_comments') IS NOT NULL, 'situasi_comments exists');
SELECT ok(to_regclass('public.situasi_ews') IS NOT NULL, 'situasi_ews exists');
SELECT ok(to_regclass('public.situasi_ews_history') IS NOT NULL, 'situasi_ews_history exists');
SELECT ok(to_regclass('public.situasi_manipulation_contents') IS NOT NULL, 'situasi_manipulation_contents exists');
SELECT ok(to_regclass('public.situasi_manipulation_patterns') IS NOT NULL, 'situasi_manipulation_patterns exists');
SELECT ok(to_regclass('public.situasi_narratives') IS NOT NULL, 'situasi_narratives exists');
SELECT ok(to_regclass('public.situasi_observations') IS NOT NULL, 'situasi_observations exists');
SELECT ok(to_regclass('public.situasi_region_metrics') IS NOT NULL, 'situasi_region_metrics exists');
SELECT ok(to_regclass('public.situasi_risk_profiles') IS NOT NULL, 'situasi_risk_profiles exists');
SELECT ok(to_regclass('public.situasi_rss_ingestion_runs') IS NOT NULL, 'situasi_rss_ingestion_runs exists');
SELECT ok(to_regclass('public.situasi_sentiment_metrics') IS NOT NULL, 'situasi_sentiment_metrics exists');
SELECT ok(to_regclass('public.situasi_system_findings') IS NOT NULL, 'situasi_system_findings exists');
SELECT ok(to_regclass('public.situasi_topic_monitoring') IS NOT NULL, 'situasi_topic_monitoring exists');
SELECT ok(to_regclass('public.situasi_topics') IS NOT NULL, 'situasi_topics exists');
SELECT ok(to_regclass('public.situasi_trend_points') IS NOT NULL, 'situasi_trend_points exists');
SELECT ok(to_regclass('public.social_campaign_approvals') IS NOT NULL, 'social_campaign_approvals exists');
SELECT ok(to_regclass('public.social_campaign_history') IS NOT NULL, 'social_campaign_history exists');
SELECT ok(to_regclass('public.social_campaign_posts') IS NOT NULL, 'social_campaign_posts exists');
SELECT ok(to_regclass('public.social_campaign_targets') IS NOT NULL, 'social_campaign_targets exists');
SELECT ok(to_regclass('public.social_campaigns') IS NOT NULL, 'social_campaigns exists');
SELECT ok(to_regclass('public.strategi_action_handoffs') IS NOT NULL, 'strategi_action_handoffs exists');
SELECT ok(to_regclass('public.strategi_approval_events') IS NOT NULL, 'strategi_approval_events exists');
SELECT ok(to_regclass('public.strategi_archives') IS NOT NULL, 'strategi_archives exists');
SELECT ok(to_regclass('public.strategi_evidence_sources') IS NOT NULL, 'strategi_evidence_sources exists');
SELECT ok(to_regclass('public.strategi_strategies') IS NOT NULL, 'strategi_strategies exists');
SELECT ok(to_regclass('public.strategi_strategy_versions') IS NOT NULL, 'strategi_strategy_versions exists');

SELECT is(
  (SELECT count(*)::integer FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')),
  50,
  'public schema includes baseline, Arsip, handoff, prompt governance, extraction, and Strategi prompt/AI run tables'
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
  'RLS is enabled on every public application table'
);

SELECT ok(
  EXISTS (
    SELECT 1
    FROM pg_constraint c
    WHERE c.conrelid = 'public.situasi_system_findings'::regclass
      AND c.conname = 'situasi_system_findings_risk_check'
      AND position('Kritis' IN pg_get_constraintdef(c.oid)) > 0
  ),
  'Situasi system finding risk constraint permits Kritis'
);

SELECT ok(
  NOT EXISTS (SELECT 1 FROM public.situasi_system_findings WHERE slug = 'demonstrasi-nasional')
  AND NOT EXISTS (SELECT 1 FROM public.situasi_ews WHERE slug = 'demonstrasi-nasional')
  AND NOT EXISTS (SELECT 1 FROM public.situasi_risk_profiles WHERE topic_slug = 'demonstrasi-nasional'),
  'known illustrative demonstrasi-nasional rows are not seeded'
);

SELECT ok(
  to_regprocedure('public.production_save_item(jsonb)') IS NOT NULL,
  'production_save_item(jsonb) RPC exists'
);

SELECT ok(
  to_regprocedure('public.persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb)') IS NOT NULL,
  'persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) RPC exists'
);


SELECT is(
  (SELECT count(*)::integer FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')
     AND left(c.relname, 8) = 'situasi_'),
  26,
  'Situasi schema includes baseline tables, prompt governance, and AI extraction results'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_constraint c
   JOIN pg_class t ON t.oid = c.conrelid
   JOIN pg_namespace n ON n.oid = t.relnamespace
   WHERE n.nspname = 'public' AND left(t.relname, 8) = 'situasi_'),
  90,
  'Situasi constraints include prompt governance and AI extraction provenance constraints'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_indexes i
   WHERE i.schemaname = 'public' AND left(i.tablename, 8) = 'situasi_'
     AND NOT EXISTS (
       SELECT 1 FROM pg_constraint c
       WHERE c.conindid = to_regclass('public.' || quote_ident(i.indexname))
     )),
  31,
  'Situasi non-constraint indexes include the extraction source lookup index'
);

SELECT ok(to_regprocedure('public.refresh_situasi_ews_for_topic(text)') IS NOT NULL,
  'refresh_situasi_ews_for_topic(text) exists');
SELECT ok(to_regprocedure('public.handle_situasi_observation_ews()') IS NOT NULL,
  'handle_situasi_observation_ews() exists');
SELECT ok(to_regprocedure('public.clear_stale_situasi_finding_risk()') IS NOT NULL,
  'clear_stale_situasi_finding_risk() exists');
SELECT ok(to_regprocedure('public.ingest_situasi_rss_observation(text,text,text,text,timestamptz,text,jsonb)') IS NOT NULL,
  'ingest_situasi_rss_observation(...) exists');
SELECT ok(to_regprocedure('public.ingest_situasi_apify_observation(text,text,text,text,text,timestamptz,text,text,jsonb)') IS NOT NULL,
  'ingest_situasi_apify_observation(...) exists');

SELECT ok(EXISTS (
  SELECT 1 FROM pg_trigger
  WHERE tgname = 'situasi_findings_clear_stale_risk' AND NOT tgisinternal
), 'findings stale-risk trigger exists');
SELECT ok(EXISTS (
  SELECT 1 FROM pg_trigger
  WHERE tgname = 'situasi_observations_refresh_ews' AND NOT tgisinternal
), 'observation EWS refresh trigger exists');

SELECT is(
  (SELECT count(*)::integer FROM pg_publication_tables
   WHERE pubname = 'supabase_realtime' AND schemaname = 'public'
     AND left(tablename, 8) = 'situasi_'),
  6,
  'exactly six Situasi tables are members of supabase_realtime'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_policies
   WHERE schemaname = 'public' AND left(tablename, 8) = 'situasi_'
     AND roles::text LIKE '%anon%'),
  0,
  'Situasi RLS policies do not grant row access to anon'
);


-- Non-Situasi clean-install catalog contract. HOF-01..06 additions are
-- excluded here and asserted separately by strategy_handoff_contract.test.sql.
-- These counts describe the disposable migration chain, not a live-production
-- parity assertion; production catalog reconciliation remains a separate task.
SELECT is(
  (SELECT count(*)::integer FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname='public' AND c.relkind IN ('r','p') AND left(c.relname,8)<>'situasi_' AND c.relname <> 'arsip_items'
     AND c.relname NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs')),
  20,
  'non-Situasi schema contains exactly 20 catalog-reconciled tables'
);
SELECT is(
  (SELECT count(*)::integer FROM information_schema.columns
   WHERE table_schema='public' AND left(table_name,8)<>'situasi_' AND table_name <> 'arsip_items'
     AND table_name NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs')
     AND NOT (table_name='strategi_action_handoffs' AND column_name='idempotency_key')
     AND NOT (table_name='production_items' AND column_name IN
       ('handoff_id','strategy_version','source_task_ids'))),
  191,
  'non-Situasi columns match the clean-install migration chain'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_constraint c
   JOIN pg_class t ON t.oid=c.conrelid JOIN pg_namespace n ON n.oid=t.relnamespace
   WHERE n.nspname='public' AND left(t.relname,8)<>'situasi_' AND t.relname <> 'arsip_items'
     AND t.relname NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs')
     AND c.conname NOT IN ('strategi_action_handoffs_idempotency_key_uidx',
       'production_items_handoff_id_fkey','production_items_source_task_ids_check',
       'production_items_strategy_version_check')),
  105,
  'non-Situasi constraints match the clean-install migration chain'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_indexes
   WHERE schemaname='public' AND left(tablename,8)<>'situasi_' AND tablename <> 'arsip_items'
     AND tablename NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs')
     AND indexname NOT IN ('strategi_action_handoffs_idempotency_key_uidx',
       'production_items_handoff_output_uidx')),
  49,
  'non-Situasi indexes match the clean-install migration chain'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_policies
   WHERE schemaname='public' AND left(tablename,8)<>'situasi_' AND tablename <> 'arsip_items'
     AND tablename NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs')),
  42,
  'non-Situasi RLS policies match the clean-install migration chain'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname='public' AND p.prokind IN ('f','p')
     AND p.proname NOT IN ('refresh_situasi_ews_for_topic','handle_situasi_observation_ews',
       'clear_stale_situasi_finding_risk','ingest_situasi_rss_observation','ingest_situasi_apify_observation',
       'persist_strategi_strategy','persist_strategi_handoff','sync_production_handoff_provenance',
       'situasi_submit_prompt_version','situasi_review_prompt_version')),
  5,
  'non-Situasi functions and RPCs match the clean-install migration chain'
);
SELECT is(
  (SELECT count(*)::integer FROM information_schema.triggers
   WHERE trigger_schema='public' AND left(event_object_table,8)<>'situasi_'
     AND trigger_name <> 'production_items_sync_handoff_provenance'),
  1,
  'the News distribution updated_at trigger is present; HOF trigger is tested separately'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_publication_tables
   WHERE pubname='supabase_realtime' AND schemaname='public'
     AND left(tablename,8)<>'situasi_'),
  0,
  'non-Situasi tables are not members of supabase_realtime'
);
SELECT ok(
  to_regclass('public.arsip_items') IS NOT NULL,
  'Arsip upgrade migration creates the persistence table on clean install'
);


SELECT is(
  (SELECT count(*)::integer
   FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   CROSS JOIN LATERAL aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) x
   JOIN pg_roles r ON r.oid=x.grantee
   WHERE n.nspname='public' AND c.relkind IN ('r','p')
     AND left(c.relname,8)<>'situasi_' AND r.rolname='anon'),
  48,
  'non-Situasi anon table grants match the observed production ACL (six tables x eight privileges)'
);
SELECT is(
  (SELECT count(*)::integer FROM information_schema.routine_privileges
   WHERE specific_schema='public'
     AND routine_name IN ('production_save_item','persist_social_campaign_atomic')
     AND grantee IN ('authenticated','service_role')
     AND privilege_type='EXECUTE'),
  4,
  'the two non-Situasi RPCs are executable by authenticated and service_role'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_policies
   WHERE schemaname='public' AND left(tablename,8)<>'situasi_'
     AND roles::text LIKE '%anon%'),
  0,
  'non-Situasi anon table grants do not create anon RLS row policies'
);

SELECT is(
  (SELECT count(*)::integer
   FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   CROSS JOIN LATERAL aclexplode(coalesce(c.relacl,acldefault('r',c.relowner))) x
   JOIN pg_roles r ON r.oid=x.grantee
   WHERE n.nspname='public' AND c.relkind IN ('r','p')
     AND left(c.relname,8)<>'situasi_' AND c.relname <> 'arsip_items'
     AND c.relname NOT IN ('strategi_strategy_versions','strategi_action_handoffs','strategi_ai_runs') AND x.privilege_type='MAINTAIN'
     AND r.rolname IN ('anon','authenticated','service_role')),
  43,
  'PostgreSQL 17 MAINTAIN grants are preserved across the non-Situasi catalog'
);


SELECT is(
  (SELECT count(*)::integer FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname='public' AND c.relkind='S' AND left(c.relname,8)<>'situasi_'),
  0,
  'non-Situasi catalog contains no standalone sequences'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname='public' AND c.relkind IN ('v','m') AND left(c.relname,8)<>'situasi_'),
  0,
  'non-Situasi catalog contains no views or materialized views'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_type t JOIN pg_namespace n ON n.oid=t.typnamespace
   WHERE n.nspname='public' AND t.typtype IN ('e','d','r')),
  0,
  'non-Situasi catalog contains no user-defined enum, domain, or range types'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_constraint c
   JOIN pg_class r ON r.oid=c.conrelid JOIN pg_namespace n ON n.oid=r.relnamespace
   WHERE n.nspname='public' AND left(r.relname,8)<>'situasi_' AND NOT c.convalidated),
  0,
  'all non-Situasi constraints are validated'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_attribute a
   JOIN pg_class c ON c.oid=a.attrelid JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname='public' AND c.relkind IN ('r','p') AND left(c.relname,8)<>'situasi_'
     AND a.attnum>0 AND NOT a.attisdropped AND a.attacl IS NOT NULL),
  0,
  'non-Situasi tables have no column-specific ACLs'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_attribute a
   JOIN pg_class c ON c.oid=a.attrelid JOIN pg_namespace n ON n.oid=c.relnamespace
   JOIN pg_type t ON t.oid=a.atttypid
   WHERE n.nspname='public' AND c.relkind IN ('r','p') AND left(c.relname,8)<>'situasi_'
     AND a.attnum>0 AND NOT a.attisdropped
     AND a.attcollation<>0 AND a.attcollation<>t.typcollation),
  0,
  'non-Situasi columns use their type default collation'
);

SELECT * FROM finish();
ROLLBACK;
