-- Database contract for HOF-01..HOF-05. Runs only on a disposable CI database.
BEGIN;
SELECT plan(12);

SELECT ok(to_regprocedure('public.persist_strategi_strategy(jsonb)') IS NOT NULL,
  'HOF-01 versioned strategy RPC exists');
SELECT ok(to_regprocedure('public.persist_strategi_handoff(text,jsonb,jsonb)') IS NOT NULL,
  'HOF-01 handoff RPC exists');
SELECT ok(NOT has_function_privilege('anon', 'public.persist_strategi_strategy(jsonb)', 'EXECUTE'),
  'HOF-01 anonymous cannot execute strategy RPC');
SELECT ok(NOT has_function_privilege('anon', 'public.persist_strategi_handoff(text,jsonb,jsonb)', 'EXECUTE'),
  'HOF-01 anonymous cannot execute handoff RPC');
SELECT ok(has_function_privilege('authenticated', 'public.persist_strategi_strategy(jsonb)', 'EXECUTE'),
  'HOF-01 authenticated can execute strategy RPC');
SELECT ok(has_function_privilege('authenticated', 'public.persist_strategi_handoff(text,jsonb,jsonb)', 'EXECUTE'),
  'HOF-01 authenticated can execute handoff RPC');

SELECT ok(EXISTS (
  SELECT 1 FROM pg_attribute
  WHERE attrelid = 'public.strategi_action_handoffs'::regclass
    AND attname = 'strategy_version' AND NOT attisdropped
), 'HOF-05 handoff stores strategy version');
SELECT ok(EXISTS (
  SELECT 1 FROM pg_attribute
  WHERE attrelid = 'public.strategi_action_handoffs'::regclass
    AND attname = 'idempotency_key' AND attnotnull AND NOT attisdropped
), 'HOF-04 handoff idempotency key is required');
SELECT ok(EXISTS (
  SELECT 1 FROM pg_index
  WHERE indexrelid = 'public.strategi_action_handoffs_idempotency_key_uidx'::regclass
    AND indisunique
), 'HOF-04 handoff idempotency key is unique');

SELECT ok(EXISTS (
  SELECT 1 FROM pg_attribute
  WHERE attrelid = 'public.production_items'::regclass
    AND attname = 'handoff_id' AND NOT attisdropped
), 'HOF-05 production stores handoff provenance');
SELECT ok(EXISTS (
  SELECT 1 FROM pg_index
  WHERE indexrelid = 'public.production_items_handoff_output_uidx'::regclass
    AND indisunique
), 'HOF-04 production output is unique per handoff');
SELECT ok(EXISTS (
  SELECT 1 FROM pg_trigger
  WHERE tgrelid = 'public.production_items'::regclass
    AND tgname = 'production_items_sync_handoff_provenance'
    AND NOT tgisinternal
), 'HOF-05 production provenance trigger exists');

SELECT * FROM finish();
ROLLBACK;
