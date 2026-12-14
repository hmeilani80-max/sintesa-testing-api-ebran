import { supabase } from "@/integrations/supabase/client";
import type { Campaign, Post, SocialAccount } from "./sosial";

const seedIds = new Set(["CMP-015", "CMP-014"]);

export async function loadSocialCampaigns(): Promise<Campaign[] | null> {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) return null;

  const { data, error } = await (supabase as any)
    .from("social_campaigns")
    .select("id,legacy_id,snapshot")
    .order("updated_at", { ascending: false });
  if (error) throw error;

  const campaignRows = (data ?? []) as Array<{ id: string; legacy_id: string; snapshot: Campaign }>;
  const campaignIds = campaignRows.map((row) => row.id);
  const postRows = campaignIds.length
    ? await (supabase as any).from("social_campaign_posts")
      .select("campaign_id,legacy_post_id,execution_status,published_url,error_message")
      .in("campaign_id", campaignIds)
    : { data: [], error: null };
  if (postRows.error) throw postRows.error;

  const persistedPosts = new Map<string, { execution_status: string; published_url: string | null; error_message: string | null }>();
  for (const row of postRows.data ?? []) {
    persistedPosts.set(`${row.campaign_id}:${row.legacy_post_id}`, row);
  }

  return campaignRows
    .map((row) => {
      const item = row.snapshot as unknown as Campaign;
      if (!item || typeof item.id !== "string") return null;
      return {
        ...item,
        posts: item.posts.map((post) => {
          const persisted = persistedPosts.get(`${row.id}:${post.id}`);
          if (!persisted) return post;
          const knownStatuses = ["Ready", "Scheduled", "Publishing", "Published", "Failed", "Cancelled", "Needs Reconciliation"];
          return {
            ...post,
            exec: knownStatuses.includes(persisted.execution_status) ? persisted.execution_status as Post["exec"] : post.exec,
            actual: persisted.published_url ?? post.actual,
            reason: persisted.error_message ?? post.reason,
          };
        }),
      };
    })
    .filter((item): item is Campaign => Boolean(item));
}

/**
 * Saves each campaign and all child records through one PostgreSQL RPC transaction.
 * The database derives ownership from auth.uid(); no client-supplied user_id is trusted.
 */
export async function persistSocialCampaigns(
  campaigns: Campaign[],
  accounts: SocialAccount[],
) {
  const { data: auth, error: authError } = await supabase.auth.getUser();
  if (authError) throw authError;
  if (!auth.user) return;

  const realCampaigns = campaigns.filter((campaign) => !seedIds.has(campaign.id));

  for (const campaign of realCampaigns) {
    const targets = campaign.accounts.map((accountKey) => {
      const account = accounts.find((item) => item.id === accountKey);
      return {
        account_key: accountKey,
        platform: account?.platform ?? accountKey.split(":")[0] ?? "",
        handle: account?.handle ?? accountKey.split(":").slice(1).join(":"),
        snapshot: account ?? { id: accountKey },
      };
    });

    const posts = campaign.posts.map((post: Post) => ({
      legacy_post_id: post.id,
      account_key: post.accountId,
      asset_id: post.assetId,
      platform: post.platform,
      scheduled_date: post.date || null,
      scheduled_time: post.time || null,
      caption: post.caption,
      prep_status: post.prep,
      execution_status: post.exec,
      published_url: post.actual ?? null,
      error_message: post.reason ?? null,
      snapshot: post,
    }));

    const approvals = (campaign.approvals ?? []).map((approval) => ({
      decision: approval.decision,
      actor: approval.actor,
      note: approval.note ?? null,
      snapshot: approval,
    }));

    const history = campaign.history.map((entry) => ({
      event_text: entry.text,
      snapshot: entry,
    }));

    const { error } = await supabase.rpc("persist_social_campaign_atomic", {
      p_campaign: campaign,
      p_targets: targets,
      p_posts: posts,
      p_approvals: approvals,
      p_history: history,
    });
    if (error) throw error;
  }
}
