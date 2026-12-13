# Historical Reconstruction: 24 Supabase Migrations

**Audit date:** 2026-12-14  
**Repository base:** `main` (after PR #21 merge)  
**Supabase project inspected read-only:** `kaafosgeoxcqeidtzblq`  
**Purpose:** recover historical provenance, classify live-state evidence, and define a safe canonical Supabase CLI path.

## Executive result

- Remote Supabase ledger: **24** entries.
- Git-tracked SQL: **17** files under `supabase/migrations/` and **10** under `drizzle/migrations/`.
- Drizzle journal: **2** entries only (`0000`, `0001`); eight Drizzle SQL files are not represented in its journal.
- The live database has **39 public tables**. Read-only catalog inspection confirmed the core legacy, Produksi, Strategi, Situasi, social-campaign, RSS and Apify objects exist.
- Two remote entries do not yet have a distinct, confidently recovered source SQL file: `situasi_summary_exploration_seed_data` and `allow_critical_system_finding_risk`. The latter's effect may be folded into the recovered EWS engine SQL, but the separate ledger event is not independently sourced.
- Drizzle `0001_app_state_authenticated_only.sql` is journaled but has no separate remote Supabase ledger row. Its effect is visible in production: anon access is revoked and the authenticated workspace policies are present.
- Three recent Supabase CLI files in `main` have no corresponding remote ledger entry: Arsip table, Strategi handoff RPC, and social-distribution shared-workspace policy migration. The taxonomy seed migration is also not in the remote ledger.
- **No migration was applied, repaired, replayed, or changed in production.** No secret was read or changed.

## Status definitions

| Status | Meaning |
|---|---|
| **SOURCE FOUND / LIVE PRESENT** | A historical SQL source was located and the principal live object/effect is visible. This is not a claim of byte-for-byte identity unless explicitly stated. |
| **SOURCE FOUND / PARTIAL** | Source exists, but the live schema has later changes, some effects are not fully verified, or the migration includes seed/data effects needing separate treatment. |
| **SOURCE GAP** | No distinct source SQL/commit was found for that ledger entry. Do not invent a placeholder or mark it reconciled. |
| **EFFECT UNTRACKED** | The live effect exists, but no separate remote ledger entry records its provenance. |
| **LOCAL ONLY / NOT IN REMOTE LEDGER** | A checked-in Supabase CLI migration has no matching remote ledger version. Treat as pending/unapplied until proven otherwise. |

## Matrix: all 24 remote ledger entries

| # | Remote version | Ledger name | Recovered historical source | Live database evidence | Status / disposition |
|---:|---|---|---|---|---|
| 1 | `20261009100404` | `0000_create_app_state` | `drizzle/migrations/0000_create_app_state.sql`; commit `4a1251f4223988f1bf19a8fb98743e42b3fdf44b` | `public.app_state` exists; current policies are authenticated-only for keys situasi/strategi/aksi. | **SOURCE FOUND / PARTIAL.** The recovered initial SQL grants anon and creates anon policies; later Drizzle `0001` reverses that. The later policy effect is not represented by a separate Supabase ledger row. |
| 2 | `20261010014826` | `create_production_frontend_snapshot_imports` | `drizzle/migrations/0002_create_production_snapshot_imports.sql`; commit `acc402a32b16d2b386a40636eb58ecc9022fa5a2` | `public.production_snapshot_imports` exists with expected snapshot/import columns and authenticated RLS policies. | **SOURCE FOUND / LIVE PRESENT.** The source comment says the live migration was applied before the file was added to GitHub. Confirm exact constraint/index/policy equivalence in final catalog diff. |
| 3 | `20261010043049` | `create_situasi_system_findings` | `drizzle/migrations/0003_create_situasi_system_findings.sql`; commit `b3944ac6b2da6bc476f37075818276a7d8c82a5e` | `public.situasi_system_findings` exists; current row count is 0. Later EWS columns and risk constraints are present in current migration source. | **SOURCE FOUND / PARTIAL.** Historical SQL inserts four synthetic demo findings. Current zero-row count means those rows are not present now; keep all demo inserts out of the canonical production chain. |
| 4 | `20261010043655` | `situasi_all_pages_relational_data` | `drizzle/migrations/0004_situasi_all_pages_relational_data.sql`; commit `654b32b949217abc77049178f7ab24e91cf01e8f` | Situasi relational tables, indexes and authenticated RLS objects exist. | **SOURCE FOUND / PARTIAL.** The recovered file also inserts illustrative EWS/risk-profile records. Its schema/index/policy effects must be separated from demo seed statements before building a clean baseline. |
| 5 | `20261010045225` | `situasi_summary_exploration_seed_data` | No distinct file or commit independently identified. The demo inserts in Drizzle `0004` are a possible related source, not proven to be this ledger entry. | Relevant Situasi tables exist; this audit did not prove which historical seed statements produced their current contents. | **SOURCE GAP.** Recover the exact SQL from the original migration execution/export or document the provenance as unresolved. Do not infer that Drizzle `0004` is an exact substitute. |
| 6 | `20261010100359` | `situasi_schema_audit_relationships` | `drizzle/migrations/0005_situasi_schema_audit_relationships.sql`; commit `a6e440ac1769803f7a525e005ce9bce9d3aeceb1` | The monitoring-to-finding FK is visible in the live table relationship inventory; related-username index is part of the source effect. | **SOURCE FOUND / LIVE PRESENT.** Verify exact index and FK definitions in the final catalog assertion. |
| 7 | `20261010105852` | `menu_strategi_relational_schema` | `drizzle/migrations/0006_menu_strategi_relational_schema.sql`; commit `7ae3f91563ae37a1a53ebfea156697eaa5eb107a` | Strategy, version, approval, evidence, archive and handoff tables exist; `strategi_action_handoffs` currently has 0 rows. | **SOURCE FOUND / PARTIAL.** Table presence is confirmed; full column/index/policy comparison and source-data backfill provenance remain to be asserted. |
| 8 | `20261011152000` | `menu_produksi_relational_schema` | `drizzle/migrations/0007_menu_produksi_relational_schema.sql`; commit `2c8abfccff53f9afb9732d4760b4438838f32412` | `production_items`, `production_item_versions`, and `production_approval_events` exist with authenticated RLS policies. | **SOURCE FOUND / LIVE PRESENT.** This source includes an app-state import/backfill section; validate its data effect separately from DDL. |
| 9 | `20261011175954` | `produksi_approval_event_keys` | `drizzle/migrations/0008_produksi_approval_event_keys.sql`; commit `cf2cce6d1e28a9ee1f7148253a5537a54124072d` | `production_approval_events.event_key` is unique in the live table definition. | **SOURCE FOUND / PARTIAL.** The migration is a data-key normalization UPDATE, not only schema DDL. Confirm affected rows and idempotence on a disposable database; do not replay against production. |
| 10 | `20261011221351` | `produksi_server_transactions` | `drizzle/migrations/0009_produksi_server_transactions.sql`; commit `cb6680d9bc673e2028d2ee6876ba0a89855c2d08` | `public.production_save_item(jsonb)` exists. | **SOURCE FOUND / LIVE PRESENT.** Verify exact function body, grants and security mode before declaring full equivalence. |
| 11 | `20261025210937` | `create_production_prompt_templates` | `supabase/migrations/20261026000100_create_production_prompt_templates.sql`; commit `d32a3bc641e0bc13ee0aa73b2a2416d844ecdccf` | `production_prompt_templates` exists with 6 rows; output type/family constraints include social distribution after the next migration. | **SOURCE FOUND / VERSION RENAMED.** The source file uses a different timestamp. Keep the original remote version when reconstructing the ledger-aligned chain; compare the seed rows and constraints across both prompt migrations. |
| 12 | `20261025233436` | `add_social_distribution_prompt` | `supabase/migrations/20261026000200_add_social_distribution_prompt.sql`; commit `24640db15db080f3cd11322f0d70f32d101cbbf5` | Live prompt constraints allow `Distribusi Sosial` and `Social`. | **SOURCE FOUND / VERSION RENAMED.** Live constraint effect is present. Verify exact prompt seed row content and policies. |
| 13 | `20261026025520` | `create_social_campaign_relational_tables` | Exact file/version/name: `supabase/migrations/20261026025520_create_social_campaign_relational_tables.sql`. | All five social-campaign tables exist; child-owner composite foreign keys are visible. | **SOURCE FOUND / EXACT VERSION-NAME.** Still compare the full live DDL, indexes, grants and original per-owner RLS policies. |
| 14 | `20261126180943` | `add_atomic_social_campaign_persistence` | `supabase/migrations/20261127002000_add_atomic_social_campaign_persistence.sql`; source commit `dd3865685ae186c9cd4f277fbe6aad7e852c78c2`. | `persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb)` exists. Live body uses conflict target `(user_id, legacy_id)`, deletes/reinserts children and runs under invoker semantics. | **SOURCE FOUND / VERSION RENAMED.** The live function aligns with the original per-owner implementation, not the later shared-workspace variant. Do not conflate this with local-only migration `20261214000300`. |
| 15 | `20261126182359` | `situasi_ews_evidence_engine_and_rls` | `supabase/migrations/20261127010000_situasi_ews_evidence_engine.sql`; commit `853ff9b881bbd741eb8d4fe7138f6e440a02f353`. | EWS evidence columns, refresh function, observation trigger and authenticated read policies exist. | **SOURCE FOUND / VERSION RENAMED.** The live function has later refinements; compare the complete function and all checks before canonicalizing. |
| 16 | `20261126182638` | `allow_critical_system_finding_risk` | No separate source file found. The recovered EWS engine file also changes the findings risk check to include `Kritis`; whether this is the exact separate ledger operation is unproven. | EWS function emits `Kritis`; the exact live CHECK constraint definition still needs a dedicated catalog assertion. | **SOURCE GAP / POSSIBLY FOLDED INTO #15.** Recover the distinct SQL or explicitly document the fold with proof. Do not fabricate a no-op migration. |
| 17 | `20261126183019` | `clear_stale_situasi_risk_flags` | `supabase/migrations/20261127010100_clear_stale_situasi_risk_flags.sql`; commit `55acc737482da4cc8eb31d1a68de529c198518bf`, with follow-up backfill commit `34bc9afc5e43decea7230604cefa93f062cfec45`. | `clear_stale_situasi_finding_risk()` and `situasi_findings_clear_stale_risk` trigger exist. | **SOURCE FOUND / LIVE PRESENT.** Historical follow-up includes an UPDATE/backfill; test the trigger and backfill only on the disposable database. |
| 18 | `20261126183306` | `enable_situasi_ews_realtime` | `supabase/migrations/20261127010200_enable_situasi_ews_realtime.sql`; commit `b07e5e100b79c6fc1516562290a771f081324e05`. | `supabase_realtime` publication contains findings, EWS, EWS history and risk profiles. | **SOURCE FOUND / LIVE PRESENT.** Publication membership matches the four-table intent. |
| 19 | `20261126183742` | `enrich_situasi_risk_profile_dimensions` | `supabase/migrations/20261127010300_enrich_situasi_risk_profile_dimensions.sql`; commit `aee593e0fbd318dfe90c16ee55fb231ba98bd155`. | Live `refresh_situasi_ews_for_topic(text)` populates dimensions, risk details, narrative and regional labels. | **SOURCE FOUND / LIVE PRESENT.** Verify the full function body and its grants/security-definer boundary. |
| 20 | `20261126183837` | `avoid_false_growth_when_baseline_missing` | `supabase/migrations/20261127010400_avoid_false_growth_when_baseline_missing.sql`; later source commit `aba65e8057d01f8efe3d4101a94b24f9637ee247`. | Live refresh function returns zero growth when prior-period baseline is absent and records that baseline is unavailable. | **SOURCE FOUND / LIVE PRESENT.** Preserve this rule in regression tests: missing baseline must not create artificial 100% growth. |
| 21 | `20261126202344` | `add_situasi_rss_ingestion` | `supabase/migrations/20261127020000_add_situasi_rss_ingestion.sql`; commit `05e5b906890bf107cd5beffdd8476063863e8fb6`. | RSS run table and `ingest_situasi_rss_observation` RPC exist. | **SOURCE FOUND / VERSION RENAMED.** Verify unique partial index, grants and duplicate behavior on disposable DB. |
| 22 | `20261126204320` | `add_situasi_apify_ingestion` | `supabase/migrations/20261127030000_add_situasi_apify_ingestion.sql`; commit `5761813c1801b46130352c84722c06436390c95c`. | Apify run/items tables and `ingest_situasi_apify_observation` RPC exist. | **SOURCE FOUND / VERSION RENAMED.** Verify hash uniqueness, FKs, RPC grants and duplicate behavior on disposable DB. |
| 23 | `20261126204348` | `enable_situasi_apify_realtime` | `supabase/migrations/20261127030100_enable_situasi_apify_realtime.sql`; commit `1f632797acb96bbb83cfd3d732506dd2c5f6a04f`. | Publication contains `situasi_apify_ingestion_runs` and `situasi_apify_items`. | **SOURCE FOUND / VERSION RENAMED.** Publication membership matches the two-table intent. |
| 24 | `20261127000800` | `enforce_social_campaign_child_ownership` | Exact file/version/name: `supabase/migrations/20261127000800_enforce_social_campaign_child_ownership.sql`; source commit `0c6c7424229091ff6c4b8d64c8ca94ce63ef3ac8`. | Composite campaign-owner FKs exist on child tables. Existing policies remain `*_own`. | **SOURCE FOUND / EXACT VERSION-NAME.** FK effect is present. Later shared-workspace policies are not applied; they belong to a separate local-only migration. |

## Other local SQL not represented by the 24 remote ledger rows

| Local Supabase CLI file | Current live evidence | Status |
|---|---|---|
| `20261202000100_expand_situasi_topic_taxonomy.sql` | No corresponding remote ledger version. `situasi_system_findings` currently has 0 rows. | **LOCAL ONLY / NOT IN REMOTE LEDGER.** Taxonomy DML has not been proven applied. Review whether this is intended operational reference data; never treat it as observed evidence. |
| `20261214000100_create_arsip_items.sql` | `public.arsip_items` table is absent. | **LOCAL ONLY / NOT IN REMOTE LEDGER.** Not applied to inspected production database. |
| `20261214000200_persist_strategi_handoffs.sql` | `strategi_action_handoffs` table exists, but `persist_strategi_handoff(text,jsonb,jsonb)` was not found in the public function inventory. | **LOCAL ONLY / NOT IN REMOTE LEDGER.** Table existence predates this RPC and does not prove the RPC was applied. |
| `20261214000300_social_distribution_shared_workspace.sql` | Live social campaign policies are still `*_own`; live RPC still conflicts on `(user_id, legacy_id)`. | **LOCAL ONLY / NOT IN REMOTE LEDGER.** Shared-workspace policy/function behavior is not active in inspected production database. |

## Additional Drizzle-only ledger gap

`drizzle/migrations/0001_app_state_authenticated_only.sql` is present in the two-entry Drizzle journal but has no separate remote Supabase ledger version. Its effect is visible in production: anon privileges are revoked and authenticated-only policies exist. The origin may be a manual SQL Editor operation, an untracked migration, or a later migration folded into the state. Keep this as **EFFECT UNTRACKED** until the original execution record is found.

## Important live-state discrepancies and risks

1. **Social workspace policy is not active in production.** The live five campaign tables retain per-owner `*_own` policies. The shared-workspace migration in `main` is not in the 24-entry remote ledger and is not applied. The live RPC still uses the per-owner conflict target `(user_id, legacy_id)`.
2. **EWS evolution is split across multiple remote ledger rows and later local files.** The live refresh function includes the later risk-profile dimensions and missing-baseline behavior. Preserve chronological function replacements and validate the final function body, not only its existence.
3. **Demo/sample data is embedded in historical SQL.** The findings migration inserts four synthetic findings; the Situasi relational migration inserts illustrative EWS and risk-profile data. These statements must be extracted into clearly labelled fixtures or omitted from the production chain. Never seed fabricated observations or operational risk values.
4. **Ledger/file versions diverge.** Similar filenames with different timestamps are not enough to prove equivalence. Reconstructed files should use the original remote versions only after content and effect mapping is approved.
5. **Drizzle is not a safe active migration route.** Its journal accounts for only 2/10 SQL files and `drizzle.config.ts` points to `LOVABLE_DB_MIGRATION_URL`. Do not run `drizzle-kit migrate` against production.

## Canonical migration route

**Target:** Supabase CLI becomes the single forward migration authority. Drizzle SQL/journal remain immutable historical evidence; no Drizzle migration execution is allowed after the cutover.

### Stage A — finish provenance (blocked until complete)

1. Obtain the original SQL for remote rows #5 and #16 from the original SQL Editor/export or migration artifact; if unavailable, write a provenance exception with evidence and a separately reviewed semantic reconstruction.
2. Recover the exact production schema baseline for objects created before the first tracked SQL files. The current `supabase/migrations/` directory does not contain a complete clean-install history for all 39 public tables.
3. Compare every source file to the live catalog: columns/defaults/checks, PK/FK/unique constraints, indexes, RLS enabled state, policies, grants, functions (full body/security/search_path/execute grants), triggers, publication membership, extensions and data-changing statements.
4. Classify every SQL statement as schema, policy/security, routine, publication, reference-data seed, demo seed, or data backfill. Record destructive/locking impact and idempotence.
5. Resolve the untracked `0001_app_state_authenticated_only` effect and all version/name differences without fabricating ledger rows.

### Stage B — build a clean canonical Supabase CLI chain

1. Create a reviewed, chronological `supabase/migrations/` history aligned to the **24 actual remote version IDs**. Do not rename a file to a remote version until its content/effect mapping is proven.
2. Reconstruct missing baseline DDL from recovered historical SQL and verified catalog definitions. A clean database must be buildable without relying on a manually pre-populated schema.
3. Split demo/sample inserts from schema migrations. Only approved static reference taxonomy may be seeded; no synthetic observations, findings, risk scores or dashboards.
4. Keep the existing production ledger untouched. Do not use `supabase migration repair`, `supabase db push`, or direct production DDL as a shortcut.
5. Add the four local-only files only after their intended rollout order and product behavior are reviewed. In particular, test shared-workspace policies and the new handoff/archive paths independently.

### Stage C — isolated database test gate

Use an ephemeral **local Supabase stack in CI** (Supabase CLI + Docker) or a dedicated disposable Supabase project with no production credentials/data. Prefer local CI for repeatability and zero risk to the production project.

Required test sequence:

1. Start with an empty database and run the canonical chain from zero.
2. Assert the expected tables, columns, defaults, constraints, indexes, foreign keys, RLS flags, policies, grants, functions, triggers and Realtime publication membership.
3. Run database tests for:
   - app_state authenticated-only read/write and anonymous denial;
   - Produksi optimistic version conflict, immutable version snapshots and idempotent approval event keys;
   - Strategi-to-Aksi atomic handoff and rollback on invalid payload;
   - archive insert/read/update/delete and authenticated workspace access;
   - social campaign atomic parent/child persistence, rollback, ownership FK integrity, duplicate keys and the approved workspace access model;
   - EWS evidence threshold, stale-evidence clearing, baseline-missing behavior and trigger recalculation;
   - RSS/Apify idempotency, required fields, raw-item retention and observation promotion;
   - Realtime publication membership for EWS and Apify tables.
4. Assert no synthetic demo findings, risk profiles, observations, or EWS alerts are inserted by production migrations.
5. Run app integration tests against the disposable DB and confirm the migration ledger contains exactly the expected ordered versions.
6. Destroy the disposable database after CI; never point test variables at `kaafosgeoxcqeidtzblq`.

### Release gates

- Every one of the 24 remote ledger rows has a source file or an explicit, evidence-backed provenance exception.
- Every local SQL file has a status and disposition.
- A clean database builds from zero with one migration tool.
- No demo/placeholder operational data is seeded.
- Schema assertions and application regression tests pass on the disposable database.
- A production drift report and rollback plan are reviewed separately.
- Production is unchanged until a separate explicit approval for a specific migration action.

## Audit commands and safety record

Read-only evidence came from GitHub commit history/diffs, tracked SQL files, the connected Supabase migration listing, table metadata, row counts for selected tables, and catalog inspection of functions, triggers, policies and Realtime publication membership.

No `supabase db push`, `supabase migration repair`, `drizzle-kit migrate`, DDL, DML, data cleanup, secret retrieval/change, or production deployment was executed.


## Approved semantic reconstruction exceptions (approved 2026-12-14)

The user approved reconstructing remote ledger rows #5 and #16 semantically from the currently inspected production schema, while retaining explicit provenance-exception labels. Neither reconstruction is claimed to be the original historical SQL.

### #5 — `20261010045225 situasi_summary_exploration_seed_data`

**Status: SEMANTIC RECONSTRUCTION / PROVENANCE EXCEPTION / NO SEED**

The current production database has zero rows in all 11 inspected Situasi tables: findings, EWS, risk profiles, trend points, actors, narratives, region metrics, sentiment metrics, clusters, observations and comments. The related Drizzle `0004` file contains illustrative rows (including `demonstrasi-nasional`) but is not proven to be the exact source of this remote ledger entry.

Approved semantic effect: do not seed any rows. Historical/demo sample data must not be replayed into production or a clean operational database. The decision record is stored at `docs/database/reconstruction/20261010045225_situasi_summary_exploration_seed_data.semantic.sql`; it is intentionally outside the Supabase CLI migration directory and is not executable by `supabase db push`.

### #16 — `20261126182638 allow_critical_system_finding_risk`

**Status: SEMANTIC RECONSTRUCTION / PROVENANCE EXCEPTION / LIVE EFFECT VERIFIED**

The live catalog confirms `situasi_system_findings_risk_check` permits exactly the current risk vocabulary including `Kritis`, alongside Rendah, Sedang and Tinggi.

Approved semantic effect: add/retain the CHECK constraint permitting `Kritis`. The minimal reconstruction is recorded at `docs/database/reconstruction/20261126182638_allow_critical_system_finding_risk.semantic.sql`. The existing checked-in EWS engine migration also contains `Kritis`; when building the canonical chain, split this effect so row #15 establishes the earlier risk vocabulary and row #16 adds `Kritis`. Do not silently fold row #16 into row #15.

### Disposable database assertions

`docs/database/reconstruction/assert_semantic_exceptions.sql` checks that the final risk CHECK permits `Kritis` and that the illustrative `demonstrasi-nasional` rows are absent from findings, EWS and risk profiles. It must only be run after the complete canonical chain has been assembled on a disposable database. It has not yet been run.

These three files are reconstruction evidence/test assets, not production migrations. They do not change the remote migration ledger or production database.
