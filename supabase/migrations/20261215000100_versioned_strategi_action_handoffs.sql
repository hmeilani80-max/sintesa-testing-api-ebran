-- Versioned, atomic and idempotent Strategi -> Aksi handoff.
-- Apply only through an explicitly approved migration process; this file is not
-- executed against production by this change.

ALTER TABLE public.strategi_action_handoffs
  ADD COLUMN IF NOT EXISTS idempotency_key text;

-- Preserve pre-existing handoffs and make each legacy row uniquely addressable.
UPDATE public.strategi_action_handoffs
SET idempotency_key = 'legacy:' || id::text
WHERE idempotency_key IS NULL;

ALTER TABLE public.strategi_action_handoffs
  ALTER COLUMN idempotency_key SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS strategi_action_handoffs_idempotency_key_uidx
  ON public.strategi_action_handoffs (idempotency_key);

-- Promote the unique index to a named constraint so ON CONFLICT can reference
-- it without colliding with the RETURNS TABLE output parameter name.
DO $
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid = 'public.strategi_action_handoffs'::regclass
      AND conname = 'strategi_action_handoffs_idempotency_key_uidx'
  ) THEN
    ALTER TABLE public.strategi_action_handoffs
      ADD CONSTRAINT strategi_action_handoffs_idempotency_key_uidx
      UNIQUE USING INDEX strategi_action_handoffs_idempotency_key_uidx;
  END IF;
END;
$;

CREATE OR REPLACE FUNCTION public.persist_strategi_strategy(p_strategy jsonb)
RETURNS TABLE(strategy_id uuid, version_number integer, updated_at timestamptz)
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_slug text;
  v_id uuid;
  v_snapshot jsonb;
  v_previous jsonb;
  v_version integer;
  v_updated timestamptz;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;
  IF jsonb_typeof(p_strategy) <> 'object' THEN
    RAISE EXCEPTION 'Strategy payload must be an object' USING ERRCODE = '22023';
  END IF;

  v_slug := NULLIF(btrim(p_strategy->>'slug'), '');
  IF v_slug IS NULL OR length(v_slug) > 160
     OR NULLIF(btrim(p_strategy->>'title'), '') IS NULL
     OR NULLIF(btrim(p_strategy->>'source'), '') IS NULL
     OR jsonb_typeof(COALESCE(p_strategy->'platforms', '[]'::jsonb)) <> 'array' THEN
    RAISE EXCEPTION 'Invalid strategy payload' USING ERRCODE = '22023';
  END IF;

  -- Serialize saves for the same slug, including first-time concurrent inserts.
  PERFORM pg_advisory_xact_lock(hashtextextended(v_slug, 0));

  INSERT INTO public.strategi_strategies (
    slug, title, source, situation_slug, situation_name, status, objective,
    context, audience, region, platforms, approach, created_by, updated_by, updated_at
  )
  VALUES (
    v_slug, p_strategy->>'title', p_strategy->>'source',
    NULLIF(p_strategy->>'situation_slug', ''),
    NULLIF(p_strategy->>'situation_name', ''),
    COALESCE(NULLIF(p_strategy->>'status', ''), 'Dalam Penyusunan'),
    COALESCE(p_strategy->>'objective', ''),
    NULLIF(p_strategy->>'context', ''),
    NULLIF(p_strategy->>'audience', ''),
    NULLIF(p_strategy->>'region', ''),
    COALESCE(p_strategy->'platforms', '[]'::jsonb),
    NULLIF(p_strategy->>'approach', ''),
    v_user, v_user, now()
  )
  ON CONFLICT (slug) DO UPDATE SET
    title = EXCLUDED.title,
    source = EXCLUDED.source,
    situation_slug = EXCLUDED.situation_slug,
    situation_name = EXCLUDED.situation_name,
    status = EXCLUDED.status,
    objective = EXCLUDED.objective,
    context = EXCLUDED.context,
    audience = EXCLUDED.audience,
    region = EXCLUDED.region,
    platforms = EXCLUDED.platforms,
    approach = EXCLUDED.approach,
    updated_by = v_user,
    updated_at = now()
  RETURNING id, strategi_strategies.updated_at
  INTO v_id, v_updated;

  v_snapshot := jsonb_build_object(
    'slug', v_slug,
    'title', p_strategy->>'title',
    'source', p_strategy->>'source',
    'situation_slug', NULLIF(p_strategy->>'situation_slug', ''),
    'situation_name', NULLIF(p_strategy->>'situation_name', ''),
    'status', COALESCE(NULLIF(p_strategy->>'status', ''), 'Dalam Penyusunan'),
    'objective', COALESCE(p_strategy->>'objective', ''),
    'context', NULLIF(p_strategy->>'context', ''),
    'audience', NULLIF(p_strategy->>'audience', ''),
    'region', NULLIF(p_strategy->>'region', ''),
    'platforms', COALESCE(p_strategy->'platforms', '[]'::jsonb),
    'approach', NULLIF(p_strategy->>'approach', '')
  );

  SELECT sv.version_number, sv.snapshot
    INTO v_version, v_previous
  FROM public.strategi_strategy_versions sv
  WHERE sv.strategy_id = v_id
  ORDER BY sv.version_number DESC
  LIMIT 1
  FOR UPDATE;

  IF v_version IS NULL THEN
    v_version := 1;
    INSERT INTO public.strategi_strategy_versions
      (strategy_id, version_number, snapshot, change_note, created_by)
    VALUES (v_id, v_version, v_snapshot, 'Initial snapshot', v_user);
  ELSIF v_previous IS DISTINCT FROM v_snapshot THEN
    v_version := v_version + 1;
    INSERT INTO public.strategi_strategy_versions
      (strategy_id, version_number, snapshot, change_note, created_by)
    VALUES (v_id, v_version, v_snapshot, 'Strategy changed', v_user);
  END IF;

  RETURN QUERY SELECT v_id, v_version, v_updated;
END;
$$;

CREATE OR REPLACE FUNCTION public.persist_strategi_handoff(
  p_strategy_slug text,
  p_tasks jsonb,
  p_metadata jsonb
)
RETURNS TABLE(
  handoff_id uuid,
  strategy_id uuid,
  strategy_version integer,
  created boolean,
  idempotency_key text
)
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
DECLARE
  v_user uuid := auth.uid();
  v_strategy_id uuid;
  v_version integer;
  v_snapshot jsonb;
  v_key text;
  v_handoff_id uuid;
  v_created boolean := false;
  v_metadata jsonb;
BEGIN
  IF v_user IS NULL THEN
    RAISE EXCEPTION 'Authentication required' USING ERRCODE = '42501';
  END IF;
  IF NULLIF(btrim(p_strategy_slug), '') IS NULL THEN
    RAISE EXCEPTION 'Strategy slug is required' USING ERRCODE = '22023';
  END IF;
  IF jsonb_typeof(p_tasks) IS DISTINCT FROM 'array' OR COALESCE(jsonb_array_length(p_tasks), 0) = 0 THEN
    RAISE EXCEPTION 'Tasks must be a non-empty JSON array' USING ERRCODE = '22023';
  END IF;
  IF EXISTS (
    SELECT 1
    FROM jsonb_array_elements(p_tasks) AS items(task)
    WHERE jsonb_typeof(task) <> 'object'
       OR NULLIF(btrim(task->>'id'), '') IS NULL
       OR NULLIF(btrim(task->>'title'), '') IS NULL
       OR NULLIF(btrim(task->>'type'), '') IS NULL
  ) THEN
    RAISE EXCEPTION 'Each task must contain id, title and type' USING ERRCODE = '22023';
  END IF;

  SELECT s.id INTO v_strategy_id
  FROM public.strategi_strategies s
  WHERE s.slug = p_strategy_slug
    AND s.archived_at IS NULL
  FOR UPDATE;

  IF v_strategy_id IS NULL THEN
    RAISE EXCEPTION 'Strategy not found or archived' USING ERRCODE = 'P0002';
  END IF;

  SELECT sv.version_number, sv.snapshot
    INTO v_version, v_snapshot
  FROM public.strategi_strategy_versions sv
  WHERE sv.strategy_id = v_strategy_id
  ORDER BY sv.version_number DESC
  LIMIT 1
  FOR UPDATE;

  IF v_version IS NULL THEN
    SELECT jsonb_build_object(
      'slug', s.slug, 'title', s.title, 'source', s.source,
      'situation_slug', s.situation_slug, 'situation_name', s.situation_name,
      'status', s.status, 'objective', s.objective, 'context', s.context,
      'audience', s.audience, 'region', s.region, 'platforms', s.platforms,
      'approach', s.approach
    ) INTO v_snapshot
    FROM public.strategi_strategies s WHERE s.id = v_strategy_id;

    v_version := 1;
    INSERT INTO public.strategi_strategy_versions
      (strategy_id, version_number, snapshot, change_note, created_by)
    VALUES (v_strategy_id, v_version, v_snapshot, 'Initial snapshot on handoff', v_user);
  END IF;

  v_key := 'strategy:' || v_strategy_id::text || ':v' || v_version::text
    || ':' || md5(p_tasks::text);
  IF p_metadata IS NOT NULL AND jsonb_typeof(p_metadata) IS DISTINCT FROM 'object' THEN
    RAISE EXCEPTION 'Metadata must be a JSON object' USING ERRCODE = '22023';
  END IF;
  v_metadata := COALESCE(p_metadata, '{}'::jsonb)
    || jsonb_build_object(
      'strategy_slug', p_strategy_slug,
      'title', v_snapshot->>'title',
      'situation_name', v_snapshot->>'situation_name',
      'strategy_version', v_version
    );

  UPDATE public.strategi_strategies
  SET status = 'Diteruskan ke Aksi', updated_by = v_user, updated_at = now()
  WHERE id = v_strategy_id;

  INSERT INTO public.strategi_action_handoffs (
    strategy_id, strategy_version, target_module, tasks, handoff_status,
    created_by, metadata, idempotency_key
  )
  VALUES (
    v_strategy_id, v_version, 'aksi', p_tasks, 'Diteruskan',
    v_user, v_metadata, v_key
  )
  ON CONFLICT ON CONSTRAINT strategi_action_handoffs_idempotency_key_uidx DO NOTHING
  RETURNING id INTO v_handoff_id;

  IF v_handoff_id IS NOT NULL THEN
    v_created := true;
  ELSE
    SELECT h.id INTO v_handoff_id
    FROM public.strategi_action_handoffs h
    WHERE h.idempotency_key = v_key;
  END IF;

  RETURN QUERY SELECT v_handoff_id, v_strategy_id, v_version, v_created, v_key;
END;
$$;

REVOKE ALL ON FUNCTION public.persist_strategi_strategy(jsonb) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.persist_strategi_handoff(text, jsonb, jsonb) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.persist_strategi_strategy(jsonb) TO authenticated;
GRANT EXECUTE ON FUNCTION public.persist_strategi_handoff(text, jsonb, jsonb) TO authenticated;


-- Relational provenance and cross-client duplicate protection for Produksi.
ALTER TABLE public.production_items
  ADD COLUMN IF NOT EXISTS handoff_id uuid,
  ADD COLUMN IF NOT EXISTS strategy_version integer,
  ADD COLUMN IF NOT EXISTS source_task_ids jsonb NOT NULL DEFAULT '[]'::jsonb;

ALTER TABLE public.production_items
  ADD CONSTRAINT production_items_handoff_id_fkey
  FOREIGN KEY (handoff_id) REFERENCES public.strategi_action_handoffs(id) ON DELETE SET NULL;

ALTER TABLE public.production_items
  ADD CONSTRAINT production_items_source_task_ids_check
  CHECK (jsonb_typeof(source_task_ids) = 'array');

ALTER TABLE public.production_items
  ADD CONSTRAINT production_items_strategy_version_check
  CHECK (strategy_version IS NULL OR strategy_version > 0);

CREATE UNIQUE INDEX IF NOT EXISTS production_items_handoff_output_uidx
  ON public.production_items (handoff_id, output_type)
  WHERE handoff_id IS NOT NULL;

CREATE OR REPLACE FUNCTION public.sync_production_handoff_provenance()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = public, pg_temp
AS $$
BEGIN
  NEW.handoff_id := NULLIF(NEW.snapshot->>'handoffId', '')::uuid;
  NEW.strategy_version := NULLIF(NEW.snapshot->>'strategyVersion', '')::integer;
  NEW.source_task_ids := CASE
    WHEN jsonb_typeof(NEW.snapshot->'sourceTaskIds') = 'array'
      THEN NEW.snapshot->'sourceTaskIds'
    ELSE '[]'::jsonb
  END;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS production_items_sync_handoff_provenance
  ON public.production_items;
CREATE TRIGGER production_items_sync_handoff_provenance
BEFORE INSERT OR UPDATE OF snapshot ON public.production_items
FOR EACH ROW EXECUTE FUNCTION public.sync_production_handoff_provenance();
