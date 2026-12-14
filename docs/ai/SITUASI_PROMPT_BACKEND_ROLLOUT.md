# Situasi AI backend rollout

## Current rollout: Extract stage only

The `situasi-ai-extract` Edge Function is the first AI stage exposed to authenticated users. It:

1. Verifies the caller's Supabase Auth JWT with `auth.getUser`.
2. Reads the active prompt pointer for stage key `extract` through the caller-scoped Supabase client.
3. Loads only that immutable approved prompt version.
4. Appends non-editable security/domain guardrails after the approved prompt.
5. Calls Gemini from the Edge Function using the server-side `GEMINI_API_KEY`.
6. Validates the JSON shape and verifies evidence quotes are exact substrings of the source content.
7. Returns extraction output and prompt/model provenance.

## Explicit boundaries

- Only `stage_key=extract` is enabled. `cluster` and `brief` remain disabled until separate implementation and validation.
- The function has no service-role client and does not write to any database table.
- It cannot read or mutate `situasi_ews`, EWS score formulas, weights, thresholds, risk levels, or handling status.
- The function returns `persistence: not_persisted`; a later reviewed integration must define a dedicated extraction-result table and a deterministic handoff into observations.
- A prompt version must be independently approved before it becomes active. The database review RPC rejects self-approval.
- The function does not run as part of ingestion automatically in this rollout. A caller must invoke it with an actual source item payload.

## Required Supabase Edge Function secret

Configure `GEMINI_API_KEY` in Supabase Dashboard → Edge Functions → Secrets. This is separate from any Vercel environment variable. The function uses `SITUASI_GEMINI_MODEL` optionally; default is `gemini-2.5-flash`.

## Invocation

Call `supabase.functions.invoke("situasi-ai-extract", { body: { stage_key: "extract", source_data } })` from an authenticated session. Required source fields: `title` and `content`. Optional fields: `source_url`, `published_at`, `event_province_from_collector`, `event_region_from_collector`, `profile_location`, `actor_name`, and `topic_slug`.

## Before production activation

- Apply the existing migration `20261217000000_situasi_prompt_version_approval.sql` to the target Supabase project.
- Ensure the migration's tables are exposed to the Data API for authenticated SELECT (the migration grants only SELECT).
- Deploy this Edge Function.
- Set `GEMINI_API_KEY` in Supabase Edge Function secrets.
- Submit and approve an `extract` prompt version using two different authenticated accounts.
- Run a controlled non-production request and inspect logs/output before wiring it into the collector.
