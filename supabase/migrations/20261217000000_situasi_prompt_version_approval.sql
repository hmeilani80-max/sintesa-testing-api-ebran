-- Situasi Prompt Studio: immutable prompt versions with independent review.
-- Only AI-assisted stages are configurable. Deterministic EWS rules are deliberately excluded.

CREATE TABLE IF NOT EXISTS public.situasi_prompt_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  stage_key text NOT NULL CHECK (stage_key IN ('extract', 'cluster', 'brief')),
  stage_title text NOT NULL CHECK (char_length(stage_title) BETWEEN 1 AND 200),
  version_no integer NOT NULL CHECK (version_no > 0),
  prompt_text text NOT NULL CHECK (char_length(prompt_text) BETWEEN 1 AND 20000),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (stage_key, version_no)
);

CREATE TABLE IF NOT EXISTS public.situasi_prompt_approvals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  version_id uuid NOT NULL UNIQUE REFERENCES public.situasi_prompt_versions(id) ON DELETE RESTRICT,
  decision text NOT NULL CHECK (decision IN ('approved', 'rejected')),
  reviewer_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  note text CHECK (note IS NULL OR char_length(note) <= 2000),
  reviewed_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS public.situasi_prompt_active (
  stage_key text PRIMARY KEY CHECK (stage_key IN ('extract', 'cluster', 'brief')),
  version_id uuid NOT NULL UNIQUE REFERENCES public.situasi_prompt_versions(id) ON DELETE RESTRICT,
  activated_at timestamptz NOT NULL DEFAULT now(),
  activated_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT
);

ALTER TABLE public.situasi_prompt_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.situasi_prompt_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.situasi_prompt_active ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.situasi_prompt_versions FROM anon, authenticated;
REVOKE ALL ON TABLE public.situasi_prompt_approvals FROM anon, authenticated;
REVOKE ALL ON TABLE public.situasi_prompt_active FROM anon, authenticated;
GRANT SELECT ON TABLE public.situasi_prompt_versions TO authenticated;
GRANT SELECT ON TABLE public.situasi_prompt_approvals TO authenticated;
GRANT SELECT ON TABLE public.situasi_prompt_active TO authenticated;

CREATE POLICY situasi_prompt_versions_read_authenticated
  ON public.situasi_prompt_versions FOR SELECT TO authenticated
  USING (auth.uid() IS NOT NULL);

CREATE POLICY situasi_prompt_approvals_read_authenticated
  ON public.situasi_prompt_approvals FOR SELECT TO authenticated
  USING (auth.uid() IS NOT NULL);

CREATE POLICY situasi_prompt_active_read_authenticated
  ON public.situasi_prompt_active FOR SELECT TO authenticated
  USING (auth.uid() IS NOT NULL);

CREATE OR REPLACE FUNCTION public.situasi_submit_prompt_version(
  p_stage_key text,
  p_stage_title text,
  p_prompt_text text,
  p_metadata jsonb DEFAULT '{}'::jsonb
)
RETURNS TABLE(version_id uuid, version_no integer)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_next integer;
  v_id uuid;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;
  IF p_stage_key NOT IN ('extract', 'cluster', 'brief') THEN
    RAISE EXCEPTION 'This Situasi stage is not configurable as an AI prompt' USING ERRCODE = '22023';
  END IF;
  IF p_stage_title IS NULL OR char_length(p_stage_title) NOT BETWEEN 1 AND 200 THEN
    RAISE EXCEPTION 'Invalid stage title' USING ERRCODE = '22023';
  END IF;
  IF p_prompt_text IS NULL OR char_length(p_prompt_text) NOT BETWEEN 1 AND 20000 THEN
    RAISE EXCEPTION 'Prompt must contain 1-20000 characters' USING ERRCODE = '22023';
  END IF;
  IF p_metadata IS NULL OR jsonb_typeof(p_metadata) <> 'object' THEN
    RAISE EXCEPTION 'Metadata must be a JSON object' USING ERRCODE = '22023';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtext(p_stage_key));
  SELECT COALESCE(MAX(v.version_no), 0) + 1
    INTO v_next
    FROM public.situasi_prompt_versions v
    WHERE v.stage_key = p_stage_key;

  INSERT INTO public.situasi_prompt_versions
    (stage_key, stage_title, version_no, prompt_text, metadata, created_by)
  VALUES
    (p_stage_key, p_stage_title, v_next, p_prompt_text, p_metadata, v_user)
  RETURNING id INTO v_id;

  RETURN QUERY SELECT v_id, v_next;
END;
$$;

CREATE OR REPLACE FUNCTION public.situasi_review_prompt_version(
  p_version_id uuid,
  p_decision text,
  p_note text DEFAULT NULL
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_stage_key text;
  v_author uuid;
  v_approval_id uuid;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;
  IF p_decision NOT IN ('approved', 'rejected') THEN
    RAISE EXCEPTION 'Decision must be approved or rejected' USING ERRCODE = '22023';
  END IF;
  IF p_note IS NOT NULL AND char_length(p_note) > 2000 THEN
    RAISE EXCEPTION 'Review note is too long' USING ERRCODE = '22023';
  END IF;

  SELECT v.stage_key, v.created_by
    INTO v_stage_key, v_author
    FROM public.situasi_prompt_versions v
    WHERE v.id = p_version_id
    FOR UPDATE;
  IF NOT FOUND THEN
    RAISE EXCEPTION 'Prompt version not found' USING ERRCODE = 'P0002';
  END IF;
  IF v_author = v_user THEN
    RAISE EXCEPTION 'A prompt author cannot review their own version' USING ERRCODE = '42501';
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.situasi_prompt_approvals a WHERE a.version_id = p_version_id
  ) THEN
    RAISE EXCEPTION 'This version has already been reviewed' USING ERRCODE = '23505';
  END IF;

  INSERT INTO public.situasi_prompt_approvals (version_id, decision, reviewer_id, note)
  VALUES (p_version_id, p_decision, v_user, NULLIF(btrim(p_note), ''))
  RETURNING id INTO v_approval_id;

  IF p_decision = 'approved' THEN
    INSERT INTO public.situasi_prompt_active (stage_key, version_id, activated_by)
    VALUES (v_stage_key, p_version_id, v_user)
    ON CONFLICT (stage_key) DO UPDATE
      SET version_id = EXCLUDED.version_id,
          activated_at = now(),
          activated_by = EXCLUDED.activated_by;
  END IF;

  RETURN v_approval_id;
END;
$$;

REVOKE ALL ON FUNCTION public.situasi_submit_prompt_version(text, text, text, jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.situasi_review_prompt_version(uuid, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.situasi_submit_prompt_version(text, text, text, jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.situasi_review_prompt_version(uuid, text, text) TO authenticated;

COMMENT ON TABLE public.situasi_prompt_versions IS 'Immutable submitted versions of AI prompts for Situasi stages extract, cluster, and brief. A version becomes active only after independent approval.';
COMMENT ON TABLE public.situasi_prompt_approvals IS 'Append-only approval/rejection audit trail for Situasi prompt versions.';
COMMENT ON TABLE public.situasi_prompt_active IS 'Current approved prompt version by AI stage. Not writable directly by API roles.';
