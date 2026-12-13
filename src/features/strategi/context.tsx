import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from "react";

import {
  getActionPlan,
  getChannelApproach,
  slugify,
  type Strategy,
  type StrategyTask,
} from "./data";
import {
  loadStrategies,
  loadStrategyHandoffs,
  saveStrategy,
  saveStrategyHandoff,
} from "./repository";

type Handoff = {
  strategySlug: string;
  title: string;
  situationName?: string | undefined;
  tasks: StrategyTask[];
};

type Value = {
  strategies: Strategy[];
  loading: boolean;
  error: string | null;
  addStrategy: (s: Omit<Strategy, "slug" | "status" | "updated">) => Promise<string>;
  updateStrategy: (slug: string, patch: Partial<Strategy>) => Promise<void>;
  sendToAction: (slug: string) => Promise<void>;
  handoffs: Handoff[];
};

// Keep one context instance across hot reloads so the root provider and pages always match.
const g = globalThis as unknown as { __spektraStrategyCtx?: React.Context<Value | undefined> };
const Ctx =
  g.__spektraStrategyCtx ?? (g.__spektraStrategyCtx = createContext<Value | undefined>(undefined));

export function StrategyProvider({ children }: { children: ReactNode }) {
  const [strategies, setStrategies] = useState<Strategy[]>([]);
  const [handoffs, setHandoffs] = useState<Handoff[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    void Promise.all([loadStrategies(), loadStrategyHandoffs()])
      .then(([loadedStrategies, loadedHandoffs]) => {
        if (!active) return;
        setStrategies(loadedStrategies);
        setHandoffs(loadedHandoffs);
        setError(null);
      })
      .catch((cause: unknown) => {
        if (!active) return;
        setStrategies([]);
        setHandoffs([]);
        setError(cause instanceof Error ? cause.message : "Gagal memuat Strategi dari Supabase.");
      })
      .finally(() => {
        if (active) setLoading(false);
      });
    return () => {
      active = false;
    };
  }, []);

  const addStrategy = async (s: Omit<Strategy, "slug" | "status" | "updated">) => {
    const slug = `${slugify(s.title)}-${Date.now().toString(36)}`;
    const strategy: Strategy = { ...s, slug, status: "Dalam Penyusunan", updated: "Baru saja" };
    try {
      await saveStrategy(strategy);
      setStrategies((current) => [strategy, ...current.filter((item) => item.slug !== slug)]);
      setError(null);
      return slug;
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Gagal menyimpan Strategi.");
      throw cause;
    }
  };

  const updateStrategy = async (slug: string, patch: Partial<Strategy>) => {
    const current = strategies.find((item) => item.slug === slug);
    if (!current) throw new Error("Strategi tidak ditemukan.");
    const updated: Strategy = { ...current, ...patch, updated: "Baru saja" };
    try {
      await saveStrategy(updated);
      setStrategies((items) => items.map((item) => (item.slug === slug ? updated : item)));
      setError(null);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Gagal memperbarui Strategi.");
      throw cause;
    }
  };

  const sendToAction = async (slug: string) => {
    const strategy = strategies.find((item) => item.slug === slug);
    if (!strategy) throw new Error("Strategi tidak ditemukan.");
    const tasks = getActionPlan(
      strategy.approach
        ? approachPlatforms(strategy.approach, strategy.platforms)
        : strategy.platforms,
    );
    try {
      await saveStrategyHandoff(strategy, tasks);
      setStrategies((items) =>
        items.map((item) =>
          item.slug === slug
            ? { ...item, status: "Diteruskan ke Aksi", updated: "Baru saja" }
            : item,
        ),
      );
      setHandoffs((items) => [
        { strategySlug: slug, title: strategy.title, situationName: strategy.situationName, tasks },
        ...items.filter((item) => item.strategySlug !== slug),
      ]);
      setError(null);
    } catch (cause) {
      setError(cause instanceof Error ? cause.message : "Gagal meneruskan Strategi ke Aksi.");
      throw cause;
    }
  };

  const value = useMemo<Value>(
    () => ({ strategies, handoffs, loading, error, addStrategy, updateStrategy, sendToAction }),
    [strategies, handoffs, loading, error, addStrategy, updateStrategy, sendToAction],
  );
  return <Ctx.Provider value={value}>{children}</Ctx.Provider>;
}

/** When the user overrides the recommended approach, shape the platform mix to match it. */
export function approachPlatforms(approach: string, platforms: string[]) {
  if (approach === getChannelApproach(platforms)) return platforms;
  if (approach === "News-led") return ["News"];
  if (approach === "Social-led")
    return platforms.filter((p) => p !== "News").length
      ? platforms.filter((p) => p !== "News")
      : ["X", "TikTok"];
  return Array.from(new Set(["News", ...platforms, "X"]));
}

export function useStrategies() {
  const c = useContext(Ctx);
  if (!c) throw new Error("useStrategies must be used within StrategyProvider");
  return c;
}
