import { supabase } from "@/integrations/supabase/client";
import type { ArsipItem } from "./data";

const db = supabase as any;

/** Reads only persisted archive snapshots. No frontend fixture is used as a fallback. */
export async function loadArsipItems(): Promise<ArsipItem[]> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) return [];

  const { data, error } = await db
    .from("arsip_items")
    .select("snapshot")
    .order("created_at", { ascending: false });
  if (error) throw error;

  return (data ?? [])
    .map((row: { snapshot: ArsipItem | null }) => row.snapshot)
    .filter((item: ArsipItem | null): item is ArsipItem => !!item && typeof item.id === "string");
}

/** Persists the complete archive artifact and its version/activity history as one JSON snapshot. */
export async function saveArsipItem(item: ArsipItem, file?: File): Promise<void> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Sesi login diperlukan untuk menyimpan Arsip.");

  let savedItem = item;
  let uploadedPath: string | undefined;
  if (file) {
    if (file.size > 25 * 1024 * 1024) throw new Error("Ukuran file maksimum 25 MB.");
    const safeName = file.name.replace(/[^a-zA-Z0-9._-]+/g, "_").slice(-180) || "document";
    uploadedPath = `shared/${item.id}/${safeName}`;
    const { error: uploadError } = await supabase.storage
      .from("arsip-files")
      .upload(uploadedPath, file, { contentType: file.type || "application/octet-stream", upsert: false });
    if (uploadError) throw new Error("File gagal diunggah ke penyimpanan privat: " + uploadError.message);
    savedItem = { ...item, storagePath: uploadedPath, originalFileName: file.name, downloadable: true };
  }

  const { error } = await db.from("arsip_items").upsert({
    id: item.id,
    title: item.title,
    jenis: item.jenis,
    label: item.label,
    modul: item.modul,
    reference_id: item.ref ?? null,
    owner_name: item.owner,
    unit_name: item.unit,
    classification: item.klasifikasi,
    snapshot: savedItem,
    updated_by: auth.user.id,
    updated_at: new Date().toISOString(),
  }, { onConflict: "id" });

  if (error) {
    if (uploadedPath) await supabase.storage.from("arsip-files").remove([uploadedPath]);
    throw error;
  }
}

export async function createArsipDownloadUrl(item: ArsipItem): Promise<string> {
  if (!item.storagePath) throw new Error("Arsip ini belum memiliki file asli di penyimpanan.");
  const { data, error } = await supabase.storage
    .from("arsip-files")
    .createSignedUrl(item.storagePath, 60);
  if (error || !data?.signedUrl) throw new Error("Tautan unduhan privat gagal dibuat.");
  return data.signedUrl;
}
