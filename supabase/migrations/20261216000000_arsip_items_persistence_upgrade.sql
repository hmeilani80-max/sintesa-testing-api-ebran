-- P0 Arsip persistence upgrade for existing installations.
-- Adds the relational envelope expected by src/features/arsip/repository.ts.
-- File bytes are intentionally NOT stored here; upload/storage integration is a
-- separate feature and this table only persists the complete JSON artifact snapshot.

BEGIN;

CREATE TABLE IF NOT EXISTS public.arsip_items (
  id text PRIMARY KEY,
  title text NOT NULL,
  jenis text NOT NULL,
  label text NOT NULL,
  modul text NOT NULL,
  reference_id text,
  owner_name text NOT NULL,
  unit_name text NOT NULL,
  classification text NOT NULL,
  snapshot jsonb NOT NULL,
  updated_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT arsip_items_id_nonempty CHECK (length(btrim(id)) > 0),
  CONSTRAINT arsip_items_snapshot_object CHECK (jsonb_typeof(snapshot) = 'object'),
  CONSTRAINT arsip_items_classification_check
    CHECK (classification IN ('Internal', 'Terbatas', 'Rahasia'))
);

-- Fail closed if an older/manual partial table exists with an incompatible
-- shape; do not silently bless a partial schema or overwrite user data.
DO $$
DECLARE
  required_columns text[] := ARRAY[
    'id','title','jenis','label','modul','reference_id','owner_name',
    'unit_name','classification','snapshot','updated_by','created_at','updated_at'
  ];
  missing_columns text[];
BEGIN
  SELECT array_agg(required.column_name ORDER BY required.column_name)
    INTO missing_columns
  FROM unnest(required_columns) AS required(column_name)
  WHERE NOT EXISTS (
    SELECT 1
    FROM information_schema.columns c
    WHERE c.table_schema = 'public'
      AND c.table_name = 'arsip_items'
      AND c.column_name = required.column_name
  );

  IF missing_columns IS NOT NULL THEN
    RAISE EXCEPTION 'public.arsip_items exists with incompatible shape; missing columns: %',
      array_to_string(missing_columns, ', ');
  END IF;
END;
$$;

CREATE INDEX IF NOT EXISTS arsip_items_created_at_idx
  ON public.arsip_items (created_at DESC);
CREATE INDEX IF NOT EXISTS arsip_items_modul_classification_idx
  ON public.arsip_items (modul, classification);
CREATE INDEX IF NOT EXISTS arsip_items_reference_id_idx
  ON public.arsip_items (reference_id)
  WHERE reference_id IS NOT NULL;

ALTER TABLE public.arsip_items ENABLE ROW LEVEL SECURITY;

REVOKE ALL ON TABLE public.arsip_items FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.arsip_items TO authenticated;

DROP POLICY IF EXISTS arsip_items_authenticated_workspace_access
  ON public.arsip_items;
CREATE POLICY arsip_items_authenticated_workspace_access
  ON public.arsip_items
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

COMMIT;
