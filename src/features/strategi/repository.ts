import { supabase } from "@/integrations/supabase/client";
import type { Strategy, StrategyTask } from "./data";

// Strategy tables/RPCs are not yet represented in the generated Supabase Database type.
// Keep the narrow repository boundary untyped until the generated schema is reconciled.
// eslint-disable-next-line @typescript-eslint/no-explicit-any
const db = supabase as any;

type StrategyRow = {
  slug: string; title: string; source: "Situasi" | "Input Manual";
  situation_slug: string | null; situation_name: string | null;
  status: Strategy["status"]; objective: string; context: string | null;
  audience: string | null; region: string | null; platforms: string[] | null;
  approach: Strategy["approach"] | null; updated_at: string;
};

export type StrategyHandoff = {
  handoffId: string;
  strategySlug: string;
  strategyVersion: number;
  title: string;
  situationName?: string;
  tasks: StrategyTask[];
  createdAt: string;
  status: "Diteruskan" | "Diproses" | "Selesai" | "Dibatalkan";
};

function fromRow(row: StrategyRow): Strategy {
  return {
    slug: row.slug, title: row.title, source: row.source,
    situationSlug: row.situation_slug ?? undefined,
    situationName: row.situation_name ?? undefined, status: row.status,
    updated: new Intl.DateTimeFormat("id-ID", { dateStyle: "medium", timeStyle: "short" }).format(new Date(row.updated_at)),
    objective: row.objective ?? "", context: row.context ?? undefined,
    audience: row.audience ?? undefined, region: row.region ?? undefined,
    platforms: Array.isArray(row.platforms) ? row.platforms : [],
    approach: row.approach ?? undefined,
  };
}

async function requireUser() {
  const { data, error } = await supabase.auth.getUser();
  if (error) throw error;
  if (!data.user) throw new Error("Sesi login diperlukan untuk mengakses Strategi.");
  return data.user;
}

/** Strategi is read from the normalized relational table, never app_state. */
export async function loadStrategies(): Promise<Strategy[]> {
  await requireUser();
  const { data, error } = await db.from("strategi_strategies")
    .select("slug,title,source,situation_slug,situation_name,status,objective,context,audience,region,platforms,approach,updated_at")
    .is("archived_at", null).order("updated_at", { ascending: false });
  if (error) throw error;
  return (data ?? []).map(fromRow);
}

/** Strategy row and immutable version snapshot are persisted by one database transaction. */
export async function saveStrategy(strategy: Strategy): Promise<number> {
  await requireUser();
  const { data, error } = await db.rpc("persist_strategi_strategy", {
    p_strategy: {
      slug: strategy.slug, title: strategy.title, source: strategy.source,
      situation_slug: strategy.situationSlug ?? null,
      situation_name: strategy.situationName ?? null, status: strategy.status,
      objective: strategy.objective, context: strategy.context ?? null,
      audience: strategy.audience ?? null, region: strategy.region ?? null,
      platforms: strategy.platforms, approach: strategy.approach ?? null,
    },
  });
  if (error) throw error;
  const row = Array.isArray(data) ? data[0] : data;
  if (!row || !Number.isInteger(row.version_number) || row.version_number < 1) {
    throw new Error("Strategi tersimpan tanpa nomor versi yang dapat diverifikasi.");
  }
  return row.version_number as number;
}

/** Handoff RPC is atomic and computes its idempotency key from strategy version + task payload. */
export async function saveStrategyHandoff(strategy: Strategy, tasks: StrategyTask[]) {
  await requireUser();
  const { data, error } = await db.rpc("persist_strategi_handoff", {
    p_strategy_slug: strategy.slug,
    p_tasks: tasks,
    p_metadata: {
      strategy_slug: strategy.slug, title: strategy.title,
      situation_name: strategy.situationName ?? null,
    },
  });
  if (error) throw error;
  const row = Array.isArray(data) ? data[0] : data;
  if (!row?.handoff_id || !Number.isInteger(row.strategy_version)) {
    throw new Error("Handoff tersimpan tanpa identitas dan versi yang dapat diverifikasi.");
  }
  return {
    handoffId: row.handoff_id as string,
    strategyVersion: row.strategy_version as number,
    created: row.created === true,
  };
}

export async function loadStrategyHandoffs(): Promise<StrategyHandoff[]> {
  await requireUser();
  const { data, error } = await db.from("strategi_action_handoffs")
    .select("id,strategy_version,handoff_status,tasks,metadata,created_at")
    .order("created_at", { ascending: false });
  if (error) throw error;
  const latest = new Map<string, StrategyHandoff>();
  for (const row of data ?? []) {
    const slug = row.metadata?.strategy_slug;
    if (typeof slug !== "string" || latest.has(slug)) continue;
    latest.set(slug, {
      handoffId: row.id,
      strategySlug: slug,
      strategyVersion: Number(row.strategy_version ?? 0),
      title: typeof row.metadata?.title === "string" ? row.metadata.title : slug,
      situationName: typeof row.metadata?.situation_name === "string" ? row.metadata.situation_name : undefined,
      tasks: Array.isArray(row.tasks) ? row.tasks : [],
      createdAt: row.created_at,
      status: row.handoff_status,
    });
  }
  return [...latest.values()];
}
