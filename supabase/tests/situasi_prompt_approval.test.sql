BEGIN;
SELECT plan(10);

SELECT ok(
  (SELECT c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relname = 'situasi_prompt_versions'),
  'Prompt versions table has RLS enabled'
);
SELECT ok(
  (SELECT c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relname = 'situasi_prompt_approvals'),
  'Prompt approvals table has RLS enabled'
);
SELECT ok(
  (SELECT c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relname = 'situasi_prompt_active'),
  'Active prompt pointer table has RLS enabled'
);
SELECT ok(
  has_table_privilege('authenticated', 'public.situasi_prompt_versions', 'SELECT')
  AND NOT has_table_privilege('authenticated', 'public.situasi_prompt_versions', 'INSERT')
  AND NOT has_table_privilege('authenticated', 'public.situasi_prompt_versions', 'UPDATE')
  AND NOT has_table_privilege('authenticated', 'public.situasi_prompt_versions', 'DELETE'),
  'Authenticated users can read immutable versions but cannot mutate them directly'
);
SELECT ok(
  NOT has_table_privilege('anon', 'public.situasi_prompt_versions', 'SELECT')
  AND NOT has_table_privilege('anon', 'public.situasi_prompt_approvals', 'SELECT')
  AND NOT has_table_privilege('anon', 'public.situasi_prompt_active', 'SELECT'),
  'Anonymous role cannot read Situasi prompt configuration'
);
SELECT ok(
  has_function_privilege('authenticated', 'public.situasi_submit_prompt_version(text,text,text,jsonb)', 'EXECUTE')
  AND NOT has_function_privilege('anon', 'public.situasi_submit_prompt_version(text,text,text,jsonb)', 'EXECUTE')
  AND NOT EXISTS (SELECT 1 FROM pg_proc p CROSS JOIN LATERAL aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a WHERE p.oid = 'public.situasi_submit_prompt_version(text,text,text,jsonb)'::regprocedure AND a.grantee = 0 AND a.privilege_type = 'EXECUTE'),
  'Only authenticated users can submit a prompt version'
);
SELECT ok(
  has_function_privilege('authenticated', 'public.situasi_review_prompt_version(uuid,text,text)', 'EXECUTE')
  AND NOT has_function_privilege('anon', 'public.situasi_review_prompt_version(uuid,text,text)', 'EXECUTE')
  AND NOT EXISTS (SELECT 1 FROM pg_proc p CROSS JOIN LATERAL aclexplode(COALESCE(p.proacl, acldefault('f', p.proowner))) a WHERE p.oid = 'public.situasi_review_prompt_version(uuid,text,text)'::regprocedure AND a.grantee = 0 AND a.privilege_type = 'EXECUTE'),
  'Only authenticated users can review a prompt version'
);
SELECT ok(
  (SELECT prosecdef FROM pg_proc WHERE oid = 'public.situasi_submit_prompt_version(text,text,text,jsonb)'::regprocedure)
  AND (SELECT prosecdef FROM pg_proc WHERE oid = 'public.situasi_review_prompt_version(uuid,text,text)'::regprocedure),
  'Write RPCs run with controlled definer privileges'
);
SELECT ok(
  (SELECT pg_get_functiondef('public.situasi_review_prompt_version(uuid,text,text)'::regprocedure) LIKE '%v_author = v_user%'),
  'Review RPC prevents authors from approving their own prompt'
);
SELECT ok(
  (SELECT pg_get_functiondef('public.situasi_review_prompt_version(uuid,text,text)'::regprocedure) LIKE '%situasi_prompt_active%'),
  'Only the review RPC activates an approved prompt version'
);

SELECT * FROM finish();
ROLLBACK;
