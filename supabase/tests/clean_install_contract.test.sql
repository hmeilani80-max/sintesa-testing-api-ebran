-- Clean-install contract for the Sintesa public schema.
-- Runs only against the disposable Supabase database in CI.
-- Assertions only: no application data is inserted, updated, or deleted.

BEGIN;
SELECT plan(76);

SELECT has_table('public', 'app_state');
SELECT has_table('public', 'production_approval_events');
SELECT has_table('public', 'production_item_versions');
SELECT has_table('public', 'production_items');
SELECT has_table('public', 'production_prompt_templates');
SELECT has_table('public', 'production_snapshot_imports');
SELECT has_table('public', 'situasi_account_profiles');
SELECT has_table('public', 'situasi_account_relations');
SELECT has_table('public', 'situasi_account_uploads');
SELECT has_table('public', 'situasi_actors');
SELECT has_table('public', 'situasi_apify_ingestion_runs');
SELECT has_table('public', 'situasi_apify_items');
SELECT has_table('public', 'situasi_clusters');
SELECT has_table('public', 'situasi_comments');
SELECT has_table('public', 'situasi_ews');
SELECT has_table('public', 'situasi_ews_history');
SELECT has_table('public', 'situasi_manipulation_contents');
SELECT has_table('public', 'situasi_manipulation_patterns');
SELECT has_table('public', 'situasi_narratives');
SELECT has_table('public', 'situasi_observations');
SELECT has_table('public', 'situasi_region_metrics');
SELECT has_table('public', 'situasi_risk_profiles');
SELECT has_table('public', 'situasi_rss_ingestion_runs');
SELECT has_table('public', 'situasi_sentiment_metrics');
SELECT has_table('public', 'situasi_system_findings');
SELECT has_table('public', 'situasi_topic_monitoring');
SELECT has_table('public', 'situasi_topics');
SELECT has_table('public', 'situasi_trend_points');
SELECT has_table('public', 'social_campaign_approvals');
SELECT has_table('public', 'social_campaign_history');
SELECT has_table('public', 'social_campaign_posts');
SELECT has_table('public', 'social_campaign_targets');
SELECT has_table('public', 'social_campaigns');
SELECT has_table('public', 'strategi_action_handoffs');
SELECT has_table('public', 'strategi_approval_events');
SELECT has_table('public', 'strategi_archives');
SELECT has_table('public', 'strategi_evidence_sources');
SELECT has_table('public', 'strategi_strategies');
SELECT has_table('public', 'strategi_strategy_versions');

SELECT is(
  (SELECT count(*)::integer FROM pg_class c
   JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relkind IN ('r', 'p')),
  39,
  'public schema contains exactly the 39 reconciled application tables'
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
  22,
  'Situasi schema contains exactly the 22 catalog-reconciled tables'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_constraint c
   JOIN pg_class t ON t.oid = c.conrelid
   JOIN pg_namespace n ON n.oid = t.relnamespace
   WHERE n.nspname = 'public' AND left(t.relname, 8) = 'situasi_'),
  60,
  'Situasi constraints match the production catalog inventory'
);

SELECT is(
  (SELECT count(*)::integer FROM pg_indexes i
   WHERE i.schemaname = 'public' AND left(i.tablename, 8) = 'situasi_'
     AND NOT EXISTS (
       SELECT 1 FROM pg_constraint c
       WHERE c.conindid = to_regclass('public.' || quote_ident(i.indexname))
     )),
  30,
  'Situasi non-constraint indexes match the production catalog inventory'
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


-- Non-Situasi catalog contract: 17 tables / 180 columns / 92 constraints / 45 indexes.
SELECT is(
  (SELECT count(*)::integer FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
   WHERE n.nspname='public' AND c.relkind IN ('r','p') AND left(c.relname,8)<>'situasi_'),
  17,
  'non-Situasi schema contains exactly 17 catalog-reconciled tables'
);
SELECT is(
  (SELECT count(*)::integer FROM information_schema.columns
   WHERE table_schema='public' AND left(table_name,8)<>'situasi_'),
  180,
  'non-Situasi columns match the production catalog'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_constraint c
   JOIN pg_class t ON t.oid=c.conrelid JOIN pg_namespace n ON n.oid=t.relnamespace
   WHERE n.nspname='public' AND left(t.relname,8)<>'situasi_'),
  92,
  'non-Situasi constraints match the production catalog'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_indexes
   WHERE schemaname='public' AND left(tablename,8)<>'situasi_'),
  45,
  'non-Situasi indexes match the production catalog'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_policies
   WHERE schemaname='public' AND left(tablename,8)<>'situasi_'),
  37,
  'non-Situasi RLS policies match the production catalog'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
   WHERE n.nspname='public' AND p.prokind IN ('f','p')
     AND p.proname NOT IN ('refresh_situasi_ews_for_topic','handle_situasi_observation_ews',
       'clear_stale_situasi_finding_risk','ingest_situasi_rss_observation','ingest_situasi_apify_observation')),
  2,
  'non-Situasi functions and RPCs match the production catalog'
);
SELECT is(
  (SELECT count(*)::integer FROM information_schema.triggers
   WHERE trigger_schema='public' AND left(event_object_table,8)<>'situasi_'),
  0,
  'non-Situasi tables have no catalog triggers'
);
SELECT is(
  (SELECT count(*)::integer FROM pg_publication_tables
   WHERE pubname='supabase_realtime' AND schemaname='public'
     AND left(tablename,8)<>'situasi_'),
  0,
  'non-Situasi tables are not members of supabase_realtime'
);
SELECT ok(
  to_regclass('public.arsip_items') IS NULL,
  'local-only arsip_items proposal is excluded from production baseline'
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
     AND left(c.relname,8)<>'situasi_' AND x.privilege_type='MAINTAIN'
     AND r.rolname IN ('anon','authenticated','service_role')),
  40,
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
