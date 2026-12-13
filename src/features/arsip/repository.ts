import { localOnlySupabase } from "@/integrations/supabase/local-only";
import type { ArsipItem } from "./data";

/**
 * Local-only adapter: `arsip_items` is absent from the production catalog.
 * Keep this persistence path disabled in production until separately approved.
 * Reads only persisted archive snapshots. No frontend fixture is used as a fallback. */
export async function loadArsipItems(): Promise<ArsipItem[]> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) return [];

  const { data, error } = await localOnlySupabase
    .from("arsip_items")
    .select("snapshot")
    .order("created_at", { ascending: false });
  if (error) throw error;

  return (data ?? [])
    .map((row: { snapshot: ArsipItem | null }) => row.snapshot)
    .filter((item: ArsipItem | null): item is ArsipItem => !!item && typeof item.id === "string");
}

/** Persists the complete archive artifact and its version/activity history as one JSON snapshot. */
export async function saveArsipItem(item: ArsipItem): Promise<void> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Sesi login diperlukan untuk menyimpan Arsip.");

  const { error } = await localOnlySupabase.from("arsip_items").upsert(
    {
      id: item.id,
      title: item.title,
      jenis: item.jenis,
      label: item.label,
      modul: item.modul,
      reference_id: item.ref ?? null,
      owner_name: item.owner,
      unit_name: item.unit,
      classification: item.klasifikasi,
      snapshot: item,
      updated_by: auth.user.id,
      updated_at: new Date().toISOString(),
    },
    { onConflict: "id" },
  );

  if (error) throw error;
}
