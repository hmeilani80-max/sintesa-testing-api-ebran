import { createServerFn } from "@tanstack/react-start";
import { z } from "zod";
import { requireSupabaseAuth } from "@/integrations/supabase/auth-middleware";

const inputSchema = z.object({ topicSlug: z.string().trim().min(1).max(160) }).strict();

type Observation = {
  observed_at: string;
  actor: string | null;
  platform: string | null;
  region: string | null;
  sentiment: string | null;
  narrative: string | null;
};

type PublishedReference = {
  id: string;
  platform: string | null;
  published_url: string | null;
  updated_at: string;
};

function uniqueCount(values: Array<string | null>) {
  return new Set(values.map((value) => value?.trim()).filter((value): value is string => Boolean(value))).size;
}

/**
 * Returns measured evidence for the selected topic.
 * "Baseline" is the preceding 7-day window; "current" is the latest 7-day window.
 * Publication figures count stored platform URLs, not provider-confirmed reach or impressions.
 */
export const getImpactMetrics = createServerFn({ method: "POST" })
  .middleware([requireSupabaseAuth])
  .inputValidator((input: unknown) => inputSchema.parse(input))
  .handler(async ({ data, context }) => {
    const db = context.supabase as any;
    const now = new Date();
    const currentStart = new Date(now.getTime() - 7 * 86400000);
    const baselineStart = new Date(now.getTime() - 14 * 86400000);
    const since = baselineStart.toISOString();
    const currentSince = currentStart.toISOString();

    const observations: Observation[] = [];
    for (let offset = 0; ; offset += 1000) {
      const page = await db
        .from("situasi_observations")
        .select("observed_at,actor,platform,region,sentiment,narrative")
        .eq("topic_slug", data.topicSlug)
        .gte("observed_at", since)
        .lte("observed_at", now.toISOString())
        .order("observed_at", { ascending: true })
        .range(offset, offset + 999);
      if (page.error) {
        console.error("[Dampak] Gagal membaca observasi Situasi", { code: page.error.code });
        throw new Error("Data observasi Situasi belum dapat dibaca. Periksa koneksi dan hak akses database.");
      }
      observations.push(...(page.data ?? []) as Observation[]);
      if ((page.data ?? []).length < 1000) break;
    }

    const baseline = observations.filter((row) => row.observed_at < currentSince);
    const current = observations.filter((row) => row.observed_at >= currentSince);
    const publicationResult = await db
      .from("social_campaign_posts")
      .select("id,platform,published_url,updated_at")
      .not("published_url", "is", null)
      .gte("updated_at", since)
      .lte("updated_at", now.toISOString())
      .order("updated_at", { ascending: false })
      .limit(1000);
    if (publicationResult.error) {
      // The Situasi metrics remain useful if the optional social table is not readable.
      console.error("[Dampak] Gagal membaca referensi publikasi sosial", { code: publicationResult.error.code });
    }
    const publicationRows = (publicationResult.data ?? []) as PublishedReference[];
    const baselinePublications = publicationRows.filter((row) => row.updated_at < currentSince);
    const currentPublications = publicationRows.filter((row) => row.updated_at >= currentSince);

    return {
      topicSlug: data.topicSlug,
      generatedAt: now.toISOString(),
      windows: { baselineStart: since, currentStart: currentSince, end: now.toISOString() },
      baseline: {
        observations: baseline.length,
        actors: uniqueCount(baseline.map((row) => row.actor)),
        regions: uniqueCount(baseline.map((row) => row.region)),
        platforms: uniqueCount(baseline.map((row) => row.platform)),
        negativeSentiment: baseline.filter((row) => row.sentiment === "Negatif").length,
      },
      current: {
        observations: current.length,
        actors: uniqueCount(current.map((row) => row.actor)),
        regions: uniqueCount(current.map((row) => row.region)),
        platforms: uniqueCount(current.map((row) => row.platform)),
        negativeSentiment: current.filter((row) => row.sentiment === "Negatif").length,
      },
      publicationReferences: {
        baseline: baselinePublications.length,
        current: currentPublications.length,
        total: publicationRows.length,
        sourceAvailable: !publicationResult.error,
        definition: "Jumlah post dengan published_url tersimpan; bukan impresi, jangkauan, atau bukti provider-confirmed.",
      },
    };
  });
