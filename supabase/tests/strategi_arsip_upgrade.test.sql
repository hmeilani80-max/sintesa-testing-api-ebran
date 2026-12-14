-- Catalog-level regression checks for the Strategi + Arsip production upgrade.
-- Deliberately avoids pgTAP has_table()/has_column() wrappers so assertions use
-- unambiguous PostgreSQL catalog predicates across pgTAP versions.
BEGIN;
SELECT plan(12);

SELECT ok(to_regclass('public.strategi_strategies') IS NOT NULL,
  'Strategi relational table exists');
SELECT ok(to_regclass('public.strategi_strategy_versions') IS NOT NULL,
  'Strategi version table exists');
SELECT ok(to_regclass('public.strategi_action_handoffs') IS NOT NULL,
  'Strategi handoff table exists');
SELECT ok(to_regclass('public.arsip_items') IS NOT NULL,
  'Arsip persistence table exists');

SELECT ok((SELECT count(*) = 3 FROM information_schema.columns
  WHERE table_schema='public' AND table_name='production_items'
    AND column_name IN ('handoff_id','strategy_version','source_task_ids')),
  'Produksi has all three handoff provenance columns');
SELECT ok((SELECT count(*) = 1 FROM information_schema.columns
  WHERE table_schema='public' AND table_name='strategi_action_handoffs'
    AND column_name='idempotency_key'),
  'Handoff has idempotency key');
SELECT ok(to_regprocedure('public.persist_strategi_strategy(jsonb)') IS NOT NULL,
  'Atomic Strategi save RPC exists');
SELECT ok(to_regprocedure('public.persist_strategi_handoff(text,jsonb,jsonb)') IS NOT NULL,
  'Idempotent Strategi handoff RPC exists');

SELECT ok((SELECT relrowsecurity FROM pg_class
  WHERE oid='public.arsip_items'::regclass),
  'Arsip RLS is enabled');
SELECT ok(EXISTS (SELECT 1 FROM pg_policies
  WHERE schemaname='public' AND tablename='arsip_items'
    AND policyname='arsip_items_authenticated_workspace_access'
    AND 'authenticated' = ANY(roles)),
  'Arsip authenticated workspace policy exists');
SELECT ok((SELECT count(*) = 13 FROM information_schema.columns
  WHERE table_schema='public' AND table_name='arsip_items'),
  'Arsip table has the complete 13-column repository contract');
SELECT ok(NOT EXISTS (SELECT 1 FROM information_schema.columns
  WHERE table_schema='public' AND table_name='arsip_items'
    AND column_name IN ('file_bytes','file_content','binary_data')),
  'Arsip metadata migration does not pretend to store uploaded file bytes');

SELECT * FROM finish();
ROLLBACK;
