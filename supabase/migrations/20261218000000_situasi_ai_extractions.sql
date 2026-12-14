-- Persist AI-assisted extraction as an isolated, human-reviewable artifact.
-- It is intentionally not connected to observations or EWS scoring.
CREATE TABLE IF NOT EXISTS public.situasi_ai_extractions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  source_item_id uuid NOT NULL REFERENCES public.situasi_apify_items(id) ON DELETE RESTRICT,
  prompt_version_id uuid NOT NULL REFERENCES public.situasi_prompt_versions(id) ON DELETE RESTRICT,
  source_fingerprint text NOT NULL CHECK (source_fingerprint ~ '^[0-9a-f]{64}$'),
  provider text NOT NULL CHECK (provider = 'Gemini'),
  model text NOT NULL CHECK (char_length(model) BETWEEN 1 AND 100),
  source_snapshot jsonb NOT NULL CHECK (jsonb_typeof(source_snapshot) = 'object'),
  result jsonb NOT NULL CHECK (jsonb_typeof(result) = 'object'),
  review_status text NOT NULL DEFAULT 'needs_review' CHECK (review_status = 'needs_review'),
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (source_item_id, prompt_version_id, source_fingerprint, model)
);

CREATE INDEX IF NOT EXISTS situasi_ai_extractions_source_created_idx
  ON public.situasi_ai_extractions (source_item_id, created_at DESC);

ALTER TABLE public.situasi_ai_extractions ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.situasi_ai_extractions FROM anon, authenticated;
GRANT SELECT, INSERT ON TABLE public.situasi_ai_extractions TO authenticated;

CREATE POLICY situasi_ai_extractions_read_authenticated
  ON public.situasi_ai_extractions FOR SELECT TO authenticated
  USING (auth.uid() IS NOT NULL);

CREATE POLICY situasi_ai_extractions_insert_own
  ON public.situasi_ai_extractions FOR INSERT TO authenticated
  WITH CHECK ((select auth.uid()) = created_by);

COMMENT ON TABLE public.situasi_ai_extractions IS 'AI extraction output for matched Situasi source items. Append-only and always needs human review; never used to calculate or update EWS.';
