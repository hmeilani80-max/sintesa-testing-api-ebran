-- HOF-01..HOF-06 contract and database regression tests.
-- Runs only against the disposable Supabase database created by GitHub Actions.
BEGIN;
SELECT plan(29);

SELECT ok(to_regprocedure('public.persist_strategi_strategy(jsonb)') IS NOT NULL, 'HOF-01 versioned strategy RPC exists');
SELECT ok(to_regprocedure('public.persist_strategi_handoff(text,jsonb,jsonb)') IS NOT NULL, 'HOF-01 handoff RPC exists');
SELECT ok(NOT has_function_privilege('anon', 'public.persist_strategi_strategy(jsonb)', 'EXECUTE'), 'HOF-01 anonymous cannot execute strategy RPC');
SELECT ok(NOT has_function_privilege('anon', 'public.persist_strategi_handoff(text,jsonb,jsonb)', 'EXECUTE'), 'HOF-01 anonymous cannot execute handoff RPC');
SELECT ok(has_function_privilege('authenticated', 'public.persist_strategi_strategy(jsonb)', 'EXECUTE'), 'HOF-01 authenticated can execute strategy RPC');
SELECT ok(has_function_privilege('authenticated', 'public.persist_strategi_handoff(text,jsonb,jsonb)', 'EXECUTE'), 'HOF-01 authenticated can execute handoff RPC');
SELECT ok(EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'public.strategi_action_handoffs'::regclass AND attname = 'strategy_version' AND NOT attisdropped), 'HOF-05 handoff stores strategy version');
SELECT ok(EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'public.strategi_action_handoffs'::regclass AND attname = 'idempotency_key' AND attnotnull AND NOT attisdropped), 'HOF-04 handoff idempotency key is required');
SELECT ok(EXISTS (SELECT 1 FROM pg_index WHERE indexrelid = 'public.strategi_action_handoffs_idempotency_key_uidx'::regclass AND indisunique), 'HOF-04 handoff idempotency key is unique');
SELECT ok(EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'public.production_items'::regclass AND attname = 'handoff_id' AND NOT attisdropped), 'HOF-05 production stores handoff provenance');
SELECT ok(EXISTS (SELECT 1 FROM pg_index WHERE indexrelid = 'public.production_items_handoff_output_uidx'::regclass AND indisunique), 'HOF-04 production output is unique per handoff');
SELECT ok(EXISTS (SELECT 1 FROM pg_trigger WHERE tgrelid = 'public.production_items'::regclass AND tgname = 'production_items_sync_handoff_provenance' AND NOT tgisinternal), 'HOF-05 production provenance trigger exists');

SELECT throws_ok(
  $$ SELECT * FROM public.persist_strategi_strategy('{"slug":"hof-unauth","title":"Unauth","source":"Input Manual","platforms":[]}'::jsonb) $$,
  '42501', 'Authentication required', 'HOF-01 rejects a missing authenticated session'
);

INSERT INTO auth.users (id, aud, role, email, encrypted_password, created_at, updated_at)
VALUES ('8f5f9b2e-4a64-4db8-a5b2-7b4a6a9a0021', 'authenticated', 'authenticated',
        'strategy-handoff-ci@example.invalid', '', now(), now())
ON CONFLICT (id) DO NOTHING;
SELECT set_config('request.jwt.claim.sub', '8f5f9b2e-4a64-4db8-a5b2-7b4a6a9a0021', true);

SELECT is(
  (SELECT version_number FROM public.persist_strategi_strategy(
    '{"slug":"hof-strategy","title":"HOF Strategy","source":"Input Manual","status":"Dalam Penyusunan","objective":"Initial objective","platforms":["News"]}'::jsonb
  )), 1, 'HOF-05 first save creates version 1'
);
SELECT is(
  (SELECT version_number FROM public.persist_strategi_strategy(
    '{"slug":"hof-strategy","title":"HOF Strategy","source":"Input Manual","status":"Dalam Penyusunan","objective":"Initial objective","platforms":["News"]}'::jsonb
  )), 1, 'HOF-05 identical save does not create another version'
);
SELECT is(
  (SELECT version_number FROM public.persist_strategi_strategy(
    '{"slug":"hof-strategy","title":"HOF Strategy","source":"Input Manual","status":"Dalam Penyusunan","objective":"Changed objective","platforms":["News"]}'::jsonb
  )), 2, 'HOF-05 meaningful strategy change creates version 2'
);

SELECT ok((SELECT created FROM public.persist_strategi_handoff(
  'hof-strategy',
  '[{"id":"task-news","title":"News brief","type":"News Article","platforms":["News"],"count":"1 article","focus":"Verified facts","priority":"Tinggi"}]'::jsonb,
  '{"origin":"pgTAP"}'::jsonb
)), 'HOF-02 first handoff is inserted');
SELECT is(
  (SELECT handoff_id FROM public.persist_strategi_handoff(
    'hof-strategy',
    '[{"id":"task-news","title":"News brief","type":"News Article","platforms":["News"],"count":"1 article","focus":"Verified facts","priority":"Tinggi"}]'::jsonb,
    '{"origin":"pgTAP"}'::jsonb
  )),
  (SELECT id FROM public.strategi_action_handoffs WHERE strategy_id = (SELECT id FROM public.strategi_strategies WHERE slug = 'hof-strategy') LIMIT 1),
  'HOF-04 repeated handoff returns the same persisted id'
);
SELECT is(
  (SELECT count(*)::integer FROM public.strategi_action_handoffs WHERE strategy_id = (SELECT id FROM public.strategi_strategies WHERE slug = 'hof-strategy')),
  1, 'HOF-04 repeated handoff creates only one row'
);
SELECT is(
  (SELECT strategy_version FROM public.strategi_action_handoffs WHERE strategy_id = (SELECT id FROM public.strategi_strategies WHERE slug = 'hof-strategy') LIMIT 1),
  2, 'HOF-05 handoff records the latest strategy version'
);
SELECT is(
  (SELECT status FROM public.strategi_strategies WHERE slug = 'hof-strategy'),
  'Diteruskan ke Aksi', 'HOF-02 strategy status is updated with successful handoff'
);

SELECT throws_ok(
  $$ SELECT * FROM public.persist_strategi_handoff('missing-strategy', '[{"id":"t","title":"T","type":"News Article"}]'::jsonb, '{}'::jsonb) $$,
  'P0002', 'Strategy not found or archived', 'HOF-01 unknown strategy is rejected'
);
SELECT throws_ok(
  $$ SELECT * FROM public.persist_strategi_handoff('hof-strategy', '[{"id":"bad"}]'::jsonb, '{}'::jsonb) $$,
  '22023', 'Each task must contain id, title and type', 'HOF-01 malformed task is rejected'
);

UPDATE public.strategi_strategies SET status = 'Dalam Penyusunan' WHERE slug = 'hof-strategy';
CREATE OR REPLACE FUNCTION public.test_fail_strategy_handoff_insert()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  RAISE EXCEPTION 'test abort handoff' USING ERRCODE = 'P0001';
END;
$$;
CREATE TRIGGER test_fail_strategy_handoff_insert
BEFORE INSERT ON public.strategi_action_handoffs
FOR EACH ROW EXECUTE FUNCTION public.test_fail_strategy_handoff_insert();
SELECT throws_ok(
  $$ SELECT * FROM public.persist_strategi_handoff('hof-strategy', '[{"id":"task-fail","title":"Fail","type":"News Article"}]'::jsonb, '{}'::jsonb) $$,
  'P0001', 'test abort handoff', 'HOF-02 injected insert failure aborts handoff transaction'
);
DROP TRIGGER test_fail_strategy_handoff_insert ON public.strategi_action_handoffs;
DROP FUNCTION public.test_fail_strategy_handoff_insert();
SELECT is(
  (SELECT status FROM public.strategi_strategies WHERE slug = 'hof-strategy'),
  'Dalam Penyusunan', 'HOF-02 strategy status rolls back when handoff insert fails'
);

INSERT INTO public.production_items (id, title, output_type, output_family, brief, content, snapshot)
VALUES (
  'PRD-HOF-001', 'HOF Production', 'News Article', 'News',
  '{}'::jsonb, '{}'::jsonb,
  jsonb_build_object(
    'id', 'PRD-HOF-001',
    'handoffId', (SELECT id FROM public.strategi_action_handoffs WHERE strategy_id = (SELECT id FROM public.strategi_strategies WHERE slug = 'hof-strategy') LIMIT 1),
    'strategyVersion', 2,
    'sourceTaskIds', jsonb_build_array('task-news')
  )
);
SELECT is(
  (SELECT strategy_version FROM public.production_items WHERE id = 'PRD-HOF-001'),
  2, 'HOF-05 production row receives strategy version from its snapshot'
);
SELECT is(
  (SELECT source_task_ids FROM public.production_items WHERE id = 'PRD-HOF-001'),
  '["task-news"]'::jsonb, 'HOF-05 production row receives source task IDs'
);
SELECT throws_ok(
  $$ INSERT INTO public.production_items (id, title, output_type, output_family, brief, content, snapshot)
     VALUES ('PRD-HOF-002', 'Duplicate HOF Production', 'News Article', 'News', '{}'::jsonb, '{}'::jsonb,
       (SELECT snapshot || jsonb_build_object('id','PRD-HOF-002') FROM public.production_items WHERE id = 'PRD-HOF-001')) $$,
  '23505', NULL, 'HOF-04 database prevents duplicate output type for one handoff'
);

SELECT set_config('request.jwt.claim.sub', '', true);
SELECT throws_ok(
  $$ SELECT * FROM public.persist_strategi_handoff('hof-strategy', '[{"id":"task-auth","title":"Auth","type":"News Article"}]'::jsonb, '{}'::jsonb) $$,
  '42501', 'Authentication required', 'HOF-01 handoff rejects a missing authenticated session'
);

SELECT * FROM finish();
ROLLBACK;
