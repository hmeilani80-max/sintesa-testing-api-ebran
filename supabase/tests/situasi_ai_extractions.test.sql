BEGIN;
SELECT plan(7);

SELECT ok(
  (SELECT c.relrowsecurity FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
   WHERE n.nspname = 'public' AND c.relname = 'situasi_ai_extractions'),
  'AI extraction results table has RLS enabled'
);
SELECT ok(
  has_table_privilege('authenticated', 'public.situasi_ai_extractions', 'SELECT')
  AND has_table_privilege('authenticated', 'public.situasi_ai_extractions', 'INSERT')
  AND NOT has_table_privilege('authenticated', 'public.situasi_ai_extractions', 'UPDATE')
  AND NOT has_table_privilege('authenticated', 'public.situasi_ai_extractions', 'DELETE'),
  'Authenticated users can read and append extraction records but cannot mutate history'
);
SELECT ok(
  NOT has_table_privilege('anon', 'public.situasi_ai_extractions', 'SELECT')
  AND NOT has_table_privilege('anon', 'public.situasi_ai_extractions', 'INSERT'),
  'Anonymous role cannot access AI extraction records'
);
SELECT ok(
  EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'situasi_ai_extractions'
    AND policyname = 'situasi_ai_extractions_read_authenticated' AND cmd = 'SELECT'
    AND 'authenticated' = ANY(roles)),
  'Extraction history is visible to authenticated workspace users'
);
SELECT ok(
  EXISTS (SELECT 1 FROM pg_policies WHERE schemaname = 'public' AND tablename = 'situasi_ai_extractions'
    AND policyname = 'situasi_ai_extractions_insert_own' AND cmd = 'INSERT'
    AND with_check LIKE '%auth.uid()%created_by%'),
  'Extraction inserts are attributed to the authenticated user'
);
SELECT ok(
  EXISTS (SELECT 1 FROM pg_constraint WHERE conrelid = 'public.situasi_ai_extractions'::regclass
    AND conname = 'situasi_ai_extractions_review_status_check'),
  'Every extraction is forced into needs_review status'
);
SELECT ok(
  NOT EXISTS (
    SELECT 1 FROM pg_trigger t
    JOIN pg_class c ON c.oid = t.tgrelid
    JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public'
      AND c.relname = 'situasi_ai_extractions'
      AND NOT t.tgisinternal
      AND pg_get_triggerdef(t.oid) ILIKE '%situasi_ews%'
  ),
  'Extraction persistence has no trigger that writes to EWS'
);

SELECT * FROM finish();
ROLLBACK;
