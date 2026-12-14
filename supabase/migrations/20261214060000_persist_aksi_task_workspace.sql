-- Shared persistence for manual Kalender & Tugas edits.
-- Source-derived task status remains owned by Produksi/Distribusi modules.
BEGIN;

CREATE TABLE IF NOT EXISTS public.aksi_task_workspace_state (
  workspace_key text PRIMARY KEY,
  snapshot jsonb NOT NULL DEFAULT '{}'::jsonb,
  updated_by uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT aksi_task_workspace_state_single_workspace
    CHECK (workspace_key = 'shared'),
  CONSTRAINT aksi_task_workspace_state_snapshot_object
    CHECK (jsonb_typeof(snapshot) = 'object')
);

ALTER TABLE public.aksi_task_workspace_state ENABLE ROW LEVEL SECURITY;
REVOKE ALL ON TABLE public.aksi_task_workspace_state FROM PUBLIC, anon;
GRANT SELECT, INSERT, UPDATE ON TABLE public.aksi_task_workspace_state TO authenticated;

DROP POLICY IF EXISTS aksi_task_workspace_state_authenticated_access
  ON public.aksi_task_workspace_state;
CREATE POLICY aksi_task_workspace_state_authenticated_access
  ON public.aksi_task_workspace_state
  FOR ALL
  TO authenticated
  USING (true)
  WITH CHECK (true);

COMMIT;
