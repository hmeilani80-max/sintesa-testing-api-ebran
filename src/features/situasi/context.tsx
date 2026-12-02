import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useState,
  type Context,
} from "react";
import type { ReactNode } from "react";

import { supabase } from "@/integrations/supabase/client";

import { type SituationEntry } from "./data";

const db = supabase as any;

type NewTopic = Pick<
  SituationEntry,
  "name" | "description" | "keywords" | "platforms"
>;

type SituationContextValue = {
  findings: SituationEntry[];
  topics: SituationEntry[];
  monitorFinding: (slug: string) => void;
  addTopic: (topic: NewTopic) => void;
};

const globalContext = globalThis as typeof globalThis & {
  __spektraSituationCtx?: Context<SituationContextValue | undefined>;
};

const SituationContext =
  globalContext.__spektraSituationCtx ??
  (globalContext.__spektraSituationCtx =
    createContext<SituationContextValue | undefined>(undefined));

function slugify(value: string): string {
  return value
    .toLowerCase()
    .trim()
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/(^-|-$)/g, "");
}

function getTodayIndonesia(): string {
  return new Intl.DateTimeFormat("id-ID", {
    day: "numeric",
    month: "long",
    year: "numeric",
    timeZone: "Asia/Jakarta",
  }).format(new Date());
}

/**
 * Sinkronkan topik ke tabel relasional Supabase.
 * Tabel ini menjadi sumber utama pembacaan Topik Pantauan.
 */
async function syncTopicToDatabase(
  topic: SituationEntry,
): Promise<boolean> {
  const { error } = await db
    .from("situasi_topics")
    .upsert(
      {
        slug: topic.slug,
        name: topic.name,
        source: topic.source,
        risk: topic.risk ?? null,
        status: topic.status,
        volume: Number(topic.volume) || 0,
        actor_count: Number(topic.actors) || 0,
        narrative_count: Number(topic.narratives) || 0,
        description: topic.description,
        platforms: topic.platforms ?? [],
        region_scope: topic.regionScope,
        keywords: topic.keywords ?? [],
        metadata: topic,
        created_by: topic.createdBy ?? null,
        updated_at: new Date().toISOString(),
      },
      { onConflict: "slug" },
    );

  if (error) {
    console.error(
      "[Situasi] Gagal menyinkronkan topik ke situasi_topics:",
      error.message,
      { slug: topic.slug },
    );
    return false;
  }

  console.info(
    "[Situasi] Topik berhasil disinkronkan:",
    topic.slug,
  );
  return true;
}

/**
 * Sinkronkan status pantauan temuan sistem ke Supabase.
 */
async function syncMonitoringToDatabase(
  slug: string,
): Promise<boolean> {
  const { error } = await db
    .from("situasi_topic_monitoring")
    .upsert(
      {
        finding_slug: slug,
        monitored_at: new Date().toISOString(),
      },
      { onConflict: "finding_slug" },
    );

  if (error) {
    console.error(
      "[Situasi] Gagal menyinkronkan pantauan ke situasi_topic_monitoring:",
      error.message,
      { slug },
    );
    return false;
  }

  console.info(
    "[Situasi] Pantauan berhasil disinkronkan:",
    slug,
  );
  return true;
}

export function SituationProvider({
  children,
}: {
  children: ReactNode;
}) {
  const [databaseFindings, setDatabaseFindings] =
    useState<SituationEntry[]>([]);
  const [databaseTopics, setDatabaseTopics] =
    useState<SituationEntry[]>([]);
  const [databaseMonitoredSlugs, setDatabaseMonitoredSlugs] =
    useState<string[]>([]);

  // Temuan Sistem selalu dibaca dari Supabase. Jika database gagal atau kosong,
  // tampilkan kondisi kosong agar data contoh tidak disamarkan sebagai temuan aktual.
  useEffect(() => {
    let cancelled = false;

    async function loadSystemFindings() {
      const { data, error } = await db
        .from("situasi_system_findings")
        .select("*")
        .order("created_at", { ascending: true });

      if (cancelled) return;

      if (error) {
        console.error(
          "[Situasi] Gagal memuat Temuan Sistem dari database:",
          error.message,
        );
        setDatabaseFindings([]);
        return;
      }

      if (!data?.length) {
        setDatabaseFindings([]);
        return;
      }

      const formatCount = (value: number) =>
        new Intl.NumberFormat("id-ID").format(Number(value) || 0);

      setDatabaseFindings(
        data.map((row) => ({
          slug: row.slug,
          name: row.name,
          source: "Temuan Sistem" as const,
          risk: row.data_quality === "sufficient" && (row.risk === "Tinggi" || row.risk === "Sedang" || row.risk === "Rendah" || row.risk === "Kritis")
            ? row.risk
            : undefined,
          status: row.data_quality === "sufficient" ? row.status : "Menunggu Data",
          volume: row.data_quality === "sufficient" ? formatCount(row.volume) : "—",
          actors: row.data_quality === "sufficient" ? formatCount(row.actor_count) : "—",
          narratives: row.data_quality === "sufficient" ? formatCount(row.narrative_count) : "—",
          since: row.since_label,
          description: row.description,
          platforms: row.platforms ?? [],
          regionScope: row.region_scope,
          keywords: row.keywords ?? [],
          detectedReason: row.data_quality === "sufficient" ? row.detected_reason ?? undefined : undefined,
          triggers: row.data_quality === "sufficient" ? row.triggers ?? [] : [],
          growth: row.data_quality === "sufficient" ? row.growth ?? undefined : undefined,
          regionsGrowing: row.data_quality === "sufficient" ? row.regions_growing ?? undefined : undefined,
          dominantNarrative: row.data_quality === "sufficient" ? row.dominant_narrative ?? undefined : undefined,
          warningStatus: row.data_quality === "sufficient" ? row.warning_status ?? undefined : "Data belum cukup",
          riskScore: row.risk_score ?? undefined,
          dataQuality: row.data_quality ?? "insufficient",
          evidenceCount: row.evidence_count ?? 0,
          lastObservedAt: row.last_observed_at ?? undefined,
        })),
      );
    }

    void loadSystemFindings();
    const channel = db
      .channel("situasi-findings-live")
      .on("postgres_changes", { event: "*", schema: "public", table: "situasi_system_findings" }, () => {
        void loadSystemFindings();
      })
      .subscribe();
    return () => {
      cancelled = true;
      void db.removeChannel(channel);
    };
  }, []);

  // Topik Pantauan dan metriknya dibaca dari tabel relasional.
  // Angka konten, aktor, dan narasi dihitung dari observasi aktual,
  // bukan metadata atau konstanta contoh frontend.
  useEffect(() => {
    let cancelled = false;

    async function loadDatabaseTopics() {
      const [topicResult, monitoringResult] = await Promise.all([
        db
          .from("situasi_topics")
          .select("slug,name,status,description,platforms,region_scope,keywords,created_at,metadata")
          .order("created_at", { ascending: false }),
        db
          .from("situasi_topic_monitoring")
          .select("finding_slug"),
      ]);

      if (cancelled) return;

      if (topicResult.error || monitoringResult.error) {
        console.error(
          "[Situasi] Gagal memuat topik atau status pantauan:",
          topicResult.error?.message ?? monitoringResult.error?.message,
        );
        setDatabaseTopics([]);
        setDatabaseMonitoredSlugs([]);
        return;
      }

      // Ambil seluruh observasi secara berpaginasi agar agregat tidak terpotong
      // oleh batas default jumlah baris PostgREST.
      const observationRows: Array<{
        topic_slug: string | null;
        actor: string | null;
        narrative: string | null;
      }> = [];
      for (let offset = 0; ; offset += 1000) {
        const page = await db
          .from("situasi_observations")
          .select("topic_slug,actor,narrative")
          .range(offset, offset + 999);

        if (cancelled) return;
        if (page.error) {
          console.error(
            "[Situasi] Gagal memuat observasi untuk agregat topik:",
            page.error.message,
          );
          setDatabaseTopics([]);
          setDatabaseMonitoredSlugs([]);
          return;
        }

        observationRows.push(...(page.data ?? []));
        if ((page.data ?? []).length < 1000) break;
      }

      setDatabaseMonitoredSlugs(
        (monitoringResult.data ?? [])
          .map((row) => row.finding_slug)
          .filter((slug): slug is string => typeof slug === "string" && slug.length > 0),
      );

      const aggregates = new Map<
        string,
        { count: number; actors: Set<string>; narratives: Set<string> }
      >();

      for (const observation of observationRows) {
        const slug = observation.topic_slug;
        if (!slug) continue;

        const aggregate = aggregates.get(slug) ?? {
          count: 0,
          actors: new Set<string>(),
          narratives: new Set<string>(),
        };
        aggregate.count += 1;
        if (observation.actor?.trim()) aggregate.actors.add(observation.actor.trim());
        if (observation.narrative?.trim()) aggregate.narratives.add(observation.narrative.trim());
        aggregates.set(slug, aggregate);
      }

      const formatCount = (value: number) =>
        new Intl.NumberFormat("id-ID").format(value);

      setDatabaseTopics(
        (topicResult.data ?? []).map((row) => {
          const metadata =
            row.metadata && typeof row.metadata === "object"
              ? row.metadata
              : {};
          const aggregate = aggregates.get(row.slug) ?? {
            count: 0,
            actors: new Set<string>(),
            narratives: new Set<string>(),
          };
          const createdAt = row.created_at ? new Date(row.created_at) : null;

          return {
            slug: row.slug,
            name: row.name,
            source: "Topik Pantauan" as const,
            status: aggregate.count > 0 ? row.status ?? "Dipantau" : "Belum ada observasi",
            volume: formatCount(aggregate.count),
            actors: formatCount(aggregate.actors.size),
            narratives: formatCount(aggregate.narratives.size),
            since:
              metadata.since ??
              (createdAt && !Number.isNaN(createdAt.getTime())
                ? createdAt.toLocaleDateString("id-ID", { timeZone: "Asia/Jakarta" })
                : "—"),
            description: row.description ?? "",
            platforms: row.platforms ?? [],
            regionScope: row.region_scope ?? "—",
            keywords: row.keywords ?? [],
            createdBy: metadata.createdBy ?? undefined,
          };
        }),
      );
    }

    void loadDatabaseTopics();
    const channel = db
      .channel("situasi-topics-live")
      .on("postgres_changes", { event: "*", schema: "public", table: "situasi_topics" }, () => {
        void loadDatabaseTopics();
      })
      .on("postgres_changes", { event: "*", schema: "public", table: "situasi_observations" }, () => {
        void loadDatabaseTopics();
      })
      .on("postgres_changes", { event: "*", schema: "public", table: "situasi_topic_monitoring" }, () => {
        void loadDatabaseTopics();
      })
      .subscribe();

    return () => {
      cancelled = true;
      void db.removeChannel(channel);
    };
  }, []);

  const topics = useMemo<SituationEntry[]>(() => {
    const monitoredSystemFindings = databaseFindings
      .filter((item) => databaseMonitoredSlugs.includes(item.slug))
      .map((item) => ({
        ...item,
        status: "Dipantau",
      }));

    return [...databaseTopics, ...monitoredSystemFindings];
  }, [databaseMonitoredSlugs, databaseTopics, databaseFindings]);

  const monitorFinding = useCallback(
    (slug: string) => {
      const finding = databaseFindings.find(
        (item) => item.slug === slug,
      );

      if (!finding) {
        console.warn(
          "[Situasi] Temuan tidak ditemukan; pantauan dibatalkan:",
          slug,
        );
        return;
      }

      // Tabel relasional menjadi sumber utama status pantauan.
      void syncMonitoringToDatabase(slug).then((saved) => {
        if (!saved) return;
        setDatabaseMonitoredSlugs((current) =>
          current.includes(slug) ? current : [...current, slug],
        );
      });
    },
    [databaseFindings],
  );

  const addTopic = useCallback(
    (topic: NewTopic) => {
      const name = topic.name.trim();

      if (!name) {
        console.warn(
          "[Situasi] Nama topik wajib diisi.",
        );
        return;
      }

      const newTopic: SituationEntry = {
        ...topic,
        name,
        description: topic.description.trim(),
        keywords: topic.keywords ?? [],
        platforms: topic.platforms ?? [],
        slug: `${slugify(name) || "topik"}-${Date.now()}-${Math.random()
          .toString(36)
          .slice(2, 7)}`,
        source: "Topik Pantauan",
        status: "Baru",
        volume: "0",
        actors: "0",
        narratives: "0",
        since: getTodayIndonesia(),
        regionScope: "Nasional",
        createdBy: "Dimas Pratama",
      };

      // Tabel relasional menjadi sumber utama topik pantauan.
      void syncTopicToDatabase(newTopic).then((saved) => {
        if (!saved) return;
        setDatabaseTopics((current) => [
          newTopic,
          ...current.filter((item) => item.slug !== newTopic.slug),
        ]);
      });
    },
    [setDatabaseTopics],
  );

  const value = useMemo<SituationContextValue>(
    () => ({
      findings: databaseFindings,
      topics,
      monitorFinding,
      addTopic,
    }),
    [databaseFindings, topics, monitorFinding, addTopic],
  );

  return (
    <SituationContext.Provider value={value}>
      {children}
    </SituationContext.Provider>
  );
}

export function useSituations(): SituationContextValue {
  const context = useContext(SituationContext);

  if (!context) {
    throw new Error(
      "useSituations must be used within SituationProvider",
    );
  }

  return context;
}
