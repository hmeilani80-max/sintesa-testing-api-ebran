import { supabase } from "@/integrations/supabase/client";
import type { Activity, BaseStatus, Note, Task } from "./tugas";

export type TaskWorkspaceState = {
  manual: Task[];
  pics: Record<string, string>;
  notes: Record<string, Note[]>;
  acts: Record<string, Activity[]>;
  statuses: Record<string, BaseStatus>;
};

export const emptyTaskWorkspaceState = (): TaskWorkspaceState => ({
  manual: [],
  pics: {},
  notes: {},
  acts: {},
  statuses: {},
});

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function parseSnapshot(value: unknown): TaskWorkspaceState {
  if (!isRecord(value)) return emptyTaskWorkspaceState();
  return {
    manual: Array.isArray(value.manual) ? value.manual as Task[] : [],
    pics: isRecord(value.pics) ? value.pics as Record<string, string> : {},
    notes: isRecord(value.notes) ? value.notes as Record<string, Note[]> : {},
    acts: isRecord(value.acts) ? value.acts as Record<string, Activity[]> : {},
    statuses: isRecord(value.statuses) ? value.statuses as Record<string, BaseStatus> : {},
  };
}

/** Shared authenticated workspace state; database RLS controls access. */
export async function loadTaskWorkspaceState(): Promise<TaskWorkspaceState> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Authentication required");

  const { data, error } = await supabase
    .from("aksi_task_workspace_state")
    .select("snapshot")
    .eq("workspace_key", "shared")
    .maybeSingle();

  if (error) throw error;
  return data ? parseSnapshot(data.snapshot) : emptyTaskWorkspaceState();
}

/** Persist all task-specific edits atomically as one workspace snapshot. */
export async function saveTaskWorkspaceState(snapshot: TaskWorkspaceState): Promise<void> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Authentication required");

  const { error } = await supabase
    .from("aksi_task_workspace_state")
    .upsert({
      workspace_key: "shared",
      snapshot,
      updated_by: auth.user.id,
      updated_at: new Date().toISOString(),
    }, { onConflict: "workspace_key" });

  if (error) throw error;
}
