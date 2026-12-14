import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from "react";
import type { ArsipItem } from "./data";
import { loadArsipItems, saveArsipItem } from "./repository";

type Value = {
  items: ArsipItem[];
  loading: boolean;
  error: string | null;
  addItem: (item: ArsipItem, file?: File) => Promise<void>;
};

// Keep one context instance across hot reloads so provider and consumers always match.
const g = globalThis as unknown as { __sintesaArsipCtx?: React.Context<Value | undefined> };
const Ctx = g.__sintesaArsipCtx ?? (g.__sintesaArsipCtx = createContext<Value | undefined>(undefined));

export function ArsipProvider({ children }: { children: ReactNode }) {
  const [items, setItems] = useState<ArsipItem[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    void loadArsipItems()
      .then((records) => {
        if (!active) return;
        setItems(records);
        setError(null);
      })
      .catch((cause: unknown) => {
        if (!active) return;
        setItems([]);
        setError(cause instanceof Error ? cause.message : "Gagal memuat Arsip dari Supabase.");
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => { active = false; };
  }, []);

  const addItem = useCallback(async (item: ArsipItem, file?: File) => {
    await saveArsipItem(item, file);
    const savedItem = file ? { ...item, storagePath: `shared/${item.id}/${file.name.replace(/[^a-zA-Z0-9._-]+/g, "_").slice(-180) || "document"}`, originalFileName: file.name, downloadable: true } : item;
    setItems((current) => [savedItem, ...current.filter((entry) => entry.id !== item.id)]);
    setError(null);
  }, []);

  const value = useMemo<Value>(() => ({ items, loading, error, addItem }), [items, loading, error, addItem]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useArsip() {
  const c = useContext(Ctx);
  if (!c) throw new Error("useArsip must be used within ArsipProvider");
  return c;
}
