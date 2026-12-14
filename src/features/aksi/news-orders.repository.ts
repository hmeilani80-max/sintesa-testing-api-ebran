import { supabase } from "@/integrations/supabase/client";
import type { NewsOrder } from "./data";

export async function loadNewsOrders(): Promise<NewsOrder[]> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Sesi login diperlukan untuk memuat Distribusi News.");

  const { data, error } = await supabase
    .from("news_distribution_orders")
    .select("id,snapshot")
    .order("updated_at", { ascending: false });
  if (error) throw error;

  return (data ?? [])
    .map((row) => row.snapshot as unknown as NewsOrder)
    .filter((order) => order && typeof order.id === "string" && Array.isArray(order.channels));
}

/** Persist the complete order snapshot for one order; ownership comes from auth.uid(). */
export async function persistNewsOrder(order: NewsOrder): Promise<void> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) throw new Error("Sesi login diperlukan untuk menyimpan Distribusi News.");

  const { error } = await supabase
    .from("news_distribution_orders")
    .upsert({
      id: order.id,
      snapshot: order as unknown as import("@/integrations/supabase/types").Json,
      updated_by: auth.user.id,
    }, { onConflict: "id" });
  if (error) throw error;

  const { data: saved, error: readError } = await supabase
    .from("news_distribution_orders")
    .select("id,snapshot")
    .eq("id", order.id)
    .maybeSingle();
  if (readError || !saved) throw new Error("Order belum dapat diverifikasi setelah disimpan.");
  const snapshot = saved.snapshot as unknown as NewsOrder;
  if (snapshot.id !== order.id || snapshot.status !== order.status ||
      snapshot.approval !== order.approval || snapshot.channels.length !== order.channels.length) {
    throw new Error("Data order yang dibaca kembali tidak cocok dengan perubahan terakhir.");
  }
}
