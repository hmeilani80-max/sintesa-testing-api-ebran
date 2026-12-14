-- Strategi Prompt Studio: isolated prompt lifecycle, immutable versions and independent approval.
-- This schema is intentionally separate from Situasi prompt tables and EWS scoring.
CREATE TABLE IF NOT EXISTS public.strategi_prompt_versions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  stage_key text NOT NULL CHECK (stage_key IN ('context','research','approach','messaging','response','action_plan')),
  stage_title text NOT NULL CHECK (char_length(stage_title) BETWEEN 1 AND 200),
  version_no integer NOT NULL CHECK (version_no > 0),
  prompt_text text NOT NULL CHECK (char_length(prompt_text) BETWEEN 1 AND 20000),
  metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (jsonb_typeof(metadata) = 'object'),
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (stage_key, version_no)
);
CREATE TABLE IF NOT EXISTS public.strategi_prompt_approvals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  version_id uuid NOT NULL UNIQUE REFERENCES public.strategi_prompt_versions(id) ON DELETE RESTRICT,
  decision text NOT NULL CHECK (decision IN ('approved','rejected')),
  reviewer_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  note text CHECK (note IS NULL OR char_length(note) <= 2000),
  reviewed_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS public.strategi_prompt_active (
  stage_key text PRIMARY KEY CHECK (stage_key IN ('context','research','approach','messaging','response','action_plan')),
  version_id uuid NOT NULL UNIQUE REFERENCES public.strategi_prompt_versions(id) ON DELETE RESTRICT,
  activated_at timestamptz NOT NULL DEFAULT now(),
  activated_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT
);
ALTER TABLE public.strategi_prompt_versions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.strategi_prompt_approvals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.strategi_prompt_active ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.strategi_prompt_versions FROM anon, authenticated;
REVOKE ALL ON TABLE public.strategi_prompt_approvals FROM anon, authenticated;
REVOKE ALL ON TABLE public.strategi_prompt_active FROM anon, authenticated;
GRANT SELECT ON TABLE public.strategi_prompt_versions TO authenticated;
GRANT SELECT ON TABLE public.strategi_prompt_approvals TO authenticated;
GRANT SELECT ON TABLE public.strategi_prompt_active TO authenticated;
CREATE POLICY strategi_prompt_versions_read_authenticated ON public.strategi_prompt_versions
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY strategi_prompt_approvals_read_authenticated ON public.strategi_prompt_approvals
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY strategi_prompt_active_read_authenticated ON public.strategi_prompt_active
  FOR SELECT TO authenticated USING ((select auth.uid()) IS NOT NULL);

CREATE OR REPLACE FUNCTION public.strategi_submit_prompt_version(
  p_stage_key text, p_stage_title text, p_prompt_text text, p_metadata jsonb DEFAULT '{}'::jsonb
) RETURNS TABLE(version_id uuid, version_no integer)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, public
AS $$
DECLARE v_user uuid := auth.uid(); v_next integer; v_id uuid;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'Authentication required' USING ERRCODE='42501'; END IF;
  IF p_stage_key NOT IN ('context','research','approach','messaging','response','action_plan') THEN
    RAISE EXCEPTION 'Unknown Strategi prompt stage' USING ERRCODE='22023';
  END IF;
  IF p_stage_title IS NULL OR char_length(p_stage_title) NOT BETWEEN 1 AND 200 THEN
    RAISE EXCEPTION 'Invalid stage title' USING ERRCODE='22023';
  END IF;
  IF p_prompt_text IS NULL OR char_length(p_prompt_text) NOT BETWEEN 1 AND 20000 THEN
    RAISE EXCEPTION 'Prompt must contain 1-20000 characters' USING ERRCODE='22023';
  END IF;
  IF p_metadata IS NULL OR jsonb_typeof(p_metadata) <> 'object' THEN
    RAISE EXCEPTION 'Metadata must be a JSON object' USING ERRCODE='22023';
  END IF;
  PERFORM pg_advisory_xact_lock(hashtext('strategi:' || p_stage_key));
  SELECT COALESCE(MAX(v.version_no),0)+1 INTO v_next
    FROM public.strategi_prompt_versions v WHERE v.stage_key=p_stage_key;
  INSERT INTO public.strategi_prompt_versions(stage_key,stage_title,version_no,prompt_text,metadata,created_by)
  VALUES(p_stage_key,p_stage_title,v_next,p_prompt_text,p_metadata,v_user) RETURNING id INTO v_id;
  RETURN QUERY SELECT v_id,v_next;
END;
$$;

CREATE OR REPLACE FUNCTION public.strategi_review_prompt_version(
  p_version_id uuid, p_decision text, p_note text DEFAULT NULL
) RETURNS uuid
LANGUAGE plpgsql SECURITY DEFINER SET search_path = pg_catalog, public
AS $$
DECLARE v_user uuid := auth.uid(); v_stage_key text; v_author uuid; v_approval_id uuid;
BEGIN
  IF v_user IS NULL THEN RAISE EXCEPTION 'Authentication required' USING ERRCODE='42501'; END IF;
  IF p_decision NOT IN ('approved','rejected') THEN RAISE EXCEPTION 'Invalid decision' USING ERRCODE='22023'; END IF;
  IF p_note IS NOT NULL AND char_length(p_note)>2000 THEN RAISE EXCEPTION 'Review note too long' USING ERRCODE='22023'; END IF;
  SELECT v.stage_key,v.created_by INTO v_stage_key,v_author
    FROM public.strategi_prompt_versions v WHERE v.id=p_version_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Prompt version not found' USING ERRCODE='P0002'; END IF;
  IF v_author=v_user THEN RAISE EXCEPTION 'Author cannot review own prompt version' USING ERRCODE='42501'; END IF;
  IF EXISTS(SELECT 1 FROM public.strategi_prompt_approvals a WHERE a.version_id=p_version_id) THEN
    RAISE EXCEPTION 'Prompt version already reviewed' USING ERRCODE='23505';
  END IF;
  INSERT INTO public.strategi_prompt_approvals(version_id,decision,reviewer_id,note)
  VALUES(p_version_id,p_decision,v_user,NULLIF(btrim(p_note),'')) RETURNING id INTO v_approval_id;
  IF p_decision='approved' THEN
    INSERT INTO public.strategi_prompt_active(stage_key,version_id,activated_by)
    VALUES(v_stage_key,p_version_id,v_user)
    ON CONFLICT(stage_key) DO UPDATE SET version_id=EXCLUDED.version_id,activated_at=now(),activated_by=EXCLUDED.activated_by;
  END IF;
  RETURN v_approval_id;
END;
$$;
REVOKE ALL ON FUNCTION public.strategi_submit_prompt_version(text,text,text,jsonb) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION public.strategi_review_prompt_version(uuid,text,text) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION public.strategi_submit_prompt_version(text,text,text,jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.strategi_review_prompt_version(uuid,text,text) TO authenticated;
COMMENT ON TABLE public.strategi_prompt_versions IS 'Immutable versioned AI prompt submissions for Strategi workflow stages; isolated from Situasi prompts and EWS.';
COMMENT ON TABLE public.strategi_prompt_approvals IS 'Append-only independent approval/rejection audit trail for Strategi prompt versions.';
COMMENT ON TABLE public.strategi_prompt_active IS 'Approved active Strategi prompt per stage. Approval activates; API roles cannot write directly.';


-- Manual, review-required AI run artifacts. These records never update Strategy or EWS state.
CREATE TABLE IF NOT EXISTS public.strategi_ai_runs (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  stage_key text NOT NULL CHECK (stage_key IN ('context','research','approach','messaging','response','action_plan')),
  prompt_version_id uuid NOT NULL REFERENCES public.strategi_prompt_versions(id) ON DELETE RESTRICT,
  provider text NOT NULL CHECK (provider = 'Gemini'),
  model text NOT NULL CHECK (model = 'gemini-2.5-flash'),
  source_snapshot jsonb NOT NULL CHECK (jsonb_typeof(source_snapshot) = 'object'),
  result jsonb NOT NULL CHECK (jsonb_typeof(result) = 'object'),
  review_status text NOT NULL DEFAULT 'needs_review' CHECK (review_status IN ('needs_review','accepted','rejected')),
  created_by uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  created_at timestamptz NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS strategi_ai_runs_stage_created_idx
  ON public.strategi_ai_runs(stage_key, created_at DESC);
CREATE INDEX IF NOT EXISTS strategi_ai_runs_prompt_version_idx
  ON public.strategi_ai_runs(prompt_version_id);
ALTER TABLE public.strategi_ai_runs ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.strategi_ai_runs FROM anon, authenticated;
GRANT SELECT, INSERT ON TABLE public.strategi_ai_runs TO authenticated;
CREATE POLICY strategi_ai_runs_read_authenticated
  ON public.strategi_ai_runs FOR SELECT TO authenticated
  USING ((select auth.uid()) IS NOT NULL);
CREATE POLICY strategi_ai_runs_insert_own
  ON public.strategi_ai_runs FOR INSERT TO authenticated
  WITH CHECK ((select auth.uid()) = created_by);
COMMENT ON TABLE public.strategi_ai_runs IS 'Append-only Gemini run artifacts for approved Strategi prompts. Results require human review and never mutate Strategy, Aksi handoffs, or Situasi EWS.';
