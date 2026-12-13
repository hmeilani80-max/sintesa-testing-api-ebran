import { createContext, useContext, useMemo, useState, type ReactNode } from "react";
import type { ArsipItem } from "./data";

type Value = { items: ArsipItem[]; addItem: (item: ArsipItem) => void };

// Keep one context instance across hot reloads so provider and consumers always match.
const g = globalThis as unknown as { __sintesaArsipCtx?: React.Context<Value | undefined> };
const Ctx = g.__sintesaArsipCtx ?? (g.__sintesaArsipCtx = createContext<Value | undefined>(undefined));

export function ArsipProvider({ children }: { children: ReactNode }) {
  // Do not display the static demo archive as if it were persisted operational records.
  // A database-backed archive repository is required before real records are exposed here.
  const [items, setItems] = useState<ArsipItem[]>([]);
  const value = useMemo<Value>(() => ({
    items,
    addItem: (item) => setItems((cur) => [item, ...cur]),
  }), [items]);
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

export function useArsip() {
  const c = useContext(Ctx);
  if (!c) throw new Error("useArsip must be used within ArsipProvider");
  return c;
}
