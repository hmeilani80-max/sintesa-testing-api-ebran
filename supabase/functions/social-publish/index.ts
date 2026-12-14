import "jsr:@supabase/functions-js/edge-runtime.d.ts";

type SocialPost = {
  id: string;
  user_id: string;
  campaign_id: string;
  account_key: string;
  asset_id: string;
  platform: string;
  caption: string;
  execution_status: string;
  published_url: string | null;
  snapshot: Record<string, unknown> | null;
};

type Campaign = { id: string; user_id: string; approval_status: string | null };
type MetaAccount = { pageId: string; pageAccessToken: string };

const corsHeaders = {
  "Access-Control-Allow-Origin": "https://sintesa-testing-api-ebran.vercel.app",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Content-Type": "application/json; charset=utf-8",
};

function json(data: unknown, status = 200) {
  return new Response(JSON.stringify(data), { status, headers: corsHeaders });
}

async function rest<T>(base: string, serviceKey: string, path: string, method = "GET", body?: unknown, prefer?: string): Promise<T> {
  const response = await fetch(`${base}/rest/v1/${path}`, {
    method,
    headers: {
      apikey: serviceKey,
      Authorization: `Bearer ${serviceKey}`,
      "Content-Type": "application/json",
      ...(prefer ? { Prefer: prefer } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const raw = await response.text();
  if (!response.ok) throw new Error(`Database request failed (${response.status}): ${raw.slice(0, 300)}`);
  return (raw ? JSON.parse(raw) : null) as T;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405 });

  const supabaseUrl = Deno.env.get("SUPABASE_URL")?.replace(/\/$/, "");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const authorization = req.headers.get("Authorization");
  if (!supabaseUrl || !serviceKey) return json({ error: "Konfigurasi Supabase belum lengkap." }, 503);
  if (!authorization?.startsWith("Bearer ")) return json({ error: "Sesi login diperlukan." }, 401);

  let postId = "";
  try {
    const body = await req.json() as Record<string, unknown>;
    postId = typeof body.postId === "string" ? body.postId.trim() : "";
  } catch {
    return json({ error: "Body wajib JSON dengan postId." }, 400);
  }
  if (!/^[0-9a-f-]{36}$/i.test(postId)) return json({ error: "postId tidak valid." }, 400);

  try {
    // Resolve the caller from Supabase Auth; never trust a user_id supplied by the browser.
    const authResponse = await fetch(`${supabaseUrl}/auth/v1/user`, {
      headers: { apikey: serviceKey, Authorization: authorization },
    });
    if (!authResponse.ok) return json({ error: "Sesi login tidak valid atau telah kedaluwarsa." }, 401);
    const authUser = await authResponse.json() as { id?: string };
    if (!authUser.id) return json({ error: "Identitas pengguna tidak dapat diverifikasi." }, 401);

    const query = new URLSearchParams({ id: `eq.${postId}`, user_id: `eq.${authUser.id}`, select: "id,user_id,campaign_id,account_key,asset_id,platform,caption,execution_status,published_url,snapshot" });
    const posts = await rest<SocialPost[]>(supabaseUrl, serviceKey, `social_campaign_posts?${query.toString()}`);
    const post = posts[0];
    if (!post) return json({ error: "Post tidak ditemukan atau bukan milik pengguna yang sedang login." }, 404);

    if (post.published_url) {
      return json({ ok: true, alreadyPublished: true, status: post.execution_status, publishedUrl: post.published_url });
    }
    if (post.execution_status === "Publishing" || post.execution_status === "Needs Reconciliation") {
      return json({ error: "Post sedang diproses atau hasil provider perlu direkonsiliasi. Jangan kirim ulang untuk mencegah duplikasi." }, 409);
    }
    if (post.platform.toLocaleLowerCase("id-ID") !== "facebook") {
      return json({ error: "Adapter ini hanya mendukung Facebook Page text posts. Platform lain belum diaktifkan." }, 422);
    }
    if (!post.caption?.trim()) return json({ error: "Caption kosong; post tidak dapat diterbitkan." }, 422);

    const campaignQuery = new URLSearchParams({ id: `eq.${post.campaign_id}`, user_id: `eq.${authUser.id}`, select: "id,user_id,approval_status" });
    const campaigns = await rest<Campaign[]>(supabaseUrl, serviceKey, `social_campaigns?${campaignQuery.toString()}`);
    const campaign = campaigns[0];
    if (!campaign || campaign.approval_status !== "Disetujui") {
      return json({ error: "Publikasi ditolak: kampanye belum berstatus Disetujui." }, 409);
    }

    // The current adapter intentionally supports text-only Page posts.
    // Refuse known media payloads instead of silently dropping campaign assets.
    const snapshot = post.snapshot ?? {};
    const assetQuery = new URLSearchParams({ id: `eq.${post.asset_id}`, select: "id,snapshot" });
    const assets = await rest<Array<{ id: string; snapshot: { type?: string; content?: { assetUrl?: string } } }>>(
      supabaseUrl, serviceKey, `production_items?${assetQuery.toString()}`,
    );
    const asset = assets[0];
    if (!asset || asset.snapshot?.type !== "News Article" || asset.snapshot?.content?.assetUrl) {
      return json({ error: "Adapter ini hanya menerima asset News Article tanpa lampiran media. Carousel, Infografis, Video, dan Audio memerlukan adapter media masing-masing." }, 422);
    }
    const hasMedia = ["assetUrl", "mediaUrl", "imageUrl", "videoUrl", "media_url"].some((key) =>
      typeof snapshot[key] === "string" && Boolean((snapshot[key] as string).trim())
    );
    if (hasMedia) return json({ error: "Post memiliki lampiran media. Adapter Facebook text-only tidak akan mengabaikan aset." }, 422);

    let accountMap: Record<string, MetaAccount>;
    try {
      accountMap = JSON.parse(Deno.env.get("SOCIAL_META_PAGE_ACCOUNTS") ?? "{}") as Record<string, MetaAccount>;
    } catch {
      return json({ error: "SOCIAL_META_PAGE_ACCOUNTS harus berupa JSON valid." }, 503);
    }
    const account = accountMap[post.account_key];
    if (!account?.pageId?.trim() || !account?.pageAccessToken?.trim()) {
      return json({ error: "Akun Facebook belum memiliki pageId dan Page Access Token pada secret server." }, 503);
    }

    // Claim the row before calling the provider. A second invocation cannot publish the same row.
    const claimQuery = new URLSearchParams({
      id: `eq.${post.id}`,
      user_id: `eq.${authUser.id}`,
      execution_status: `eq.${post.execution_status}`,
      published_url: "is.null",
      select: "id",
    });
    const claimed = await rest<Array<{ id: string }>>(supabaseUrl, serviceKey, `social_campaign_posts?${claimQuery.toString()}`, "PATCH", {
      execution_status: "Publishing",
      error_message: null,
      updated_at: new Date().toISOString(),
    }, "return=representation");
    if (!claimed.length) return json({ error: "Post sudah berubah atau sedang diproses oleh worker lain." }, 409);

    const params = new URLSearchParams({
      message: post.caption,
      access_token: account.pageAccessToken,
    });
    let providerResponse: Response;
    try {
      providerResponse = await fetch(`https://graph.facebook.com/v27.0/${encodeURIComponent(account.pageId)}/feed`, {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: params.toString(),
        signal: AbortSignal.timeout(30000),
      });
    } catch (error) {
      // A network timeout may happen after Meta accepted the post. Do not auto-retry.
      await rest(supabaseUrl, serviceKey, `social_campaign_posts?id=eq.${post.id}&user_id=eq.${authUser.id}&execution_status=eq.Publishing`, "PATCH", {
        execution_status: "Needs Reconciliation",
        error_message: "Respons Meta tidak dapat dipastikan. Periksa Page sebelum mencoba ulang.",
        updated_at: new Date().toISOString(),
      }, "return=minimal");
      console.error("[Social Publisher] Meta request outcome unknown", { postId, kind: error instanceof Error ? error.name : "unknown" });
      return json({ error: "Hasil permintaan Meta tidak dapat dipastikan. Status ditahan untuk rekonsiliasi agar tidak terjadi publikasi ganda." }, 502);
    }

    const payload = await providerResponse.json().catch(() => ({})) as { id?: string; error?: { message?: string; code?: number } };
    if (!providerResponse.ok || !payload.id) {
      await rest(supabaseUrl, serviceKey, `social_campaign_posts?id=eq.${post.id}&user_id=eq.${authUser.id}`, "PATCH", {
        execution_status: "Failed",
        error_message: `Meta API ${providerResponse.status}: ${payload.error?.message ?? "Respons tidak memuat post ID"}`.slice(0, 500),
        updated_at: new Date().toISOString(),
      }, "return=minimal");
      console.error("[Social Publisher] Meta rejected publish request", { postId, status: providerResponse.status, code: payload.error?.code });
      return json({ error: "Meta menolak publikasi. Periksa izin pages_manage_posts, token Page, dan status akun." }, 502);
    }

    const publishedUrl = `https://www.facebook.com/${payload.id}`;
    await rest(supabaseUrl, serviceKey, `social_campaign_posts?id=eq.${post.id}&user_id=eq.${authUser.id}`, "PATCH", {
      execution_status: "Published",
      published_url: publishedUrl,
      error_message: null,
      updated_at: new Date().toISOString(),
      snapshot: { ...snapshot, provider: "facebook", providerPostId: payload.id, publishedUrl, providerConfirmedAt: new Date().toISOString() },
    }, "return=minimal");

    return json({ ok: true, status: "Published", provider: "facebook", providerPostId: payload.id, publishedUrl });
  } catch (error) {
    console.error("[Social Publisher] Publish failed", { postId, message: error instanceof Error ? error.message : "unknown" });
    return json({ error: "Publikasi gagal diproses. Periksa status post sebelum mencoba kembali." }, 500);
  }
});
