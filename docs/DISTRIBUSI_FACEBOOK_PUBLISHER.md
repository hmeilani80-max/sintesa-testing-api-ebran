# Facebook Page Publisher (text-only first adapter)

## What is implemented
- Authenticated Edge Function: `social-publish`.
- The function resolves the caller through Supabase Auth and scopes the post lookup to that caller's `user_id`.
- It requires the parent campaign's `approval_status = 'Disetujui'`.
- It currently publishes text-only Facebook Page posts only when the linked production asset is a `News Article` with no media URL, through Meta Graph API v27.0 `POST /{page-id}/feed`.
- It claims a post as `Publishing` before calling Meta and only stores `Published` plus a permalink after Meta returns a post ID.
- Existing published URLs are idempotently returned without another provider call.
- An ambiguous network timeout becomes `Needs Reconciliation`; it is not automatically retried because Meta may have accepted the post.
- Non-Facebook platforms, Carousel, Infografis, Video, Audio, and media-bearing posts are rejected rather than marked as published or silently stripped of media. The current social-post builder primarily targets visual assets, so a Facebook action appears only for a Facebook post linked to a text-only News Article.

## Required Edge Function secrets
Set these in Supabase Edge Function secrets; never put them in browser storage, `app_state`, or Git:
- `SOCIAL_META_PAGE_ACCOUNTS`: JSON object keyed by the exact `account_key` stored in `social_campaign_posts`, with a Page ID and Page Access Token:
  ```json
  {
    "facebook-page-account-key": {
      "pageId": "YOUR_PAGE_ID",
      "pageAccessToken": "YOUR_PAGE_ACCESS_TOKEN"
    }
  }
  ```
- Existing `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY` Edge Function environment variables.

The Page token must belong to a Page where the author can perform `CREATE_CONTENT`, with `pages_manage_posts`, `pages_read_engagement`, and `pages_show_list` permissions. See Meta's official [Page Feed publishing documentation](https://developers.facebook.com/docs/graph-api/reference/page/feed/).

## Operational enablement
1. Review and merge this code PR.
2. Configure the secret using Supabase Dashboard → Edge Functions → Secrets.
3. Deploy the `social-publish` Edge Function.
4. Confirm the relational `social_campaigns` and `social_campaign_posts` rows exist and that the account key exactly matches the secret map.
5. Approve a real text-only campaign, then use the per-post **Terbitkan ke Facebook** action.
6. Verify the returned URL in the Page and compare the saved `providerPostId`/URL with Meta.

Do not use this adapter for Instagram, Reels, photos, videos, X, TikTok, YouTube, or other channels. Those require separate platform-specific permissions and media workflows. A token's presence alone does not establish a working connection.
