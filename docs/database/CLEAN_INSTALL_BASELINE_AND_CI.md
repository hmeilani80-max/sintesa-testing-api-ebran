# Clean-install baseline and CI contract

Status: **blocked pending canonical schema reconstruction**. This document defines the required end state; it does not claim that a clean install currently succeeds.

## Production schema inventory

The read-only production catalog inspection on 2026-12-14 returned 39 tables in `public`:

- Workspace: `app_state`.
- Produksi: `production_approval_events`, `production_item_versions`, `production_items`, `production_prompt_templates`, `production_snapshot_imports`.
- Situasi: `situasi_account_profiles`, `situasi_account_relations`, `situasi_account_uploads`, `situasi_actors`, `situasi_apify_ingestion_runs`, `situasi_apify_items`, `situasi_clusters`, `situasi_comments`, `situasi_ews`, `situasi_ews_history`, `situasi_manipulation_contents`, `situasi_manipulation_patterns`, `situasi_narratives`, `situasi_observations`, `situasi_region_metrics`, `situasi_risk_profiles`, `situasi_rss_ingestion_runs`, `situasi_sentiment_metrics`, `situasi_system_findings`, `situasi_topic_monitoring`, `situasi_topics`, `situasi_trend_points`.
- Strategi: `strategi_action_handoffs`, `strategi_approval_events`, `strategi_archives`, `strategi_evidence_sources`, `strategi_strategies`, `strategi_strategy_versions`.
- Distribusi sosial: `social_campaign_approvals`, `social_campaign_history`, `social_campaign_posts`, `social_campaign_targets`, `social_campaigns`.

The SQL test in `supabase/tests/clean_install_contract.test.sql` treats this inventory as the initial contract. It also checks RLS on every table, the `Kritis` risk constraint, absence of the known illustrative `demonstrasi-nasional` rows, and the two persistence RPC signatures.

## Canonical migration sequence

The eventual chain must be ordered by dependency, not by copying filenames blindly:

1. Platform prerequisites: extensions used by the schema; Supabase-managed `auth` references are dependencies, not objects to recreate.
2. Workspace and foundational snapshot-import tables.
3. Situasi core tables, analytical tables, constraints, indexes, RLS and policies.
4. Strategi relational tables and their ownership/access rules.
5. Produksi relational tables, approval event keys and transactional RPC.
6. Prompt-template schema and its intentional reference/config rows, if those six rows are confirmed as required application configuration rather than demo content.
7. Social campaign tables, child-owner composite keys, policies and atomic persistence RPC.
8. Situasi EWS functions, triggers, risk constraints, refresh dimensions, baseline-missing behavior, RSS/Apify ingestion and Realtime publication.
9. Explicit post-schema compatibility changes that correspond to the remote 24-entry ledger.

The final chain must have one timestamped SQL migration per reconciled remote ledger entry, or a documented squash strategy with a migration-history adoption plan. Do not rewrite already-applied production history by editing old remote versions. The current local-only `arsip_items`, `persist_strategi_handoffs`, and shared-workspace social migration files are not part of the production baseline until separately reviewed and approved.

## Required source reconciliation before authoring executable baseline SQL

- Reconstruct the missing initial Situasi table-creation DDL. Current Drizzle `0004` assumes many tables already exist and contains illustrative inserts; it is not a complete baseline.
- Split all Drizzle files into schema DDL, data backfill, and demo seed. Do not replay demo inserts from Drizzle `0003` or `0004`.
- Recover exact table definitions, constraints, indexes, grants, RLS policies, functions, triggers, publications and required extensions from Git history plus read-only production catalog evidence.
- Reconcile the existing 17 Supabase CLI migration files with the 24 remote ledger versions. Preserve the approved semantic exceptions for remote entries `20261010045225` and `20261126182638`; mark them as provenance exceptions, not historical originals.
- Decide explicitly whether the 3 local-only migrations are deferred product changes or part of the future target schema. Do not silently include them in the clean-install baseline.
- The complete 39-table semantic schema is now assembled in `docs/database/reconstruction/sintesa_39_table_clean_install_baseline.semantic.sql`, using live catalog evidence for all 22 Situasi and 17 non-Situasi tables. It remains a semantic reconstruction, not a recovered historical migration chain.

## CI harness

`.github/workflows/database-clean-install.yml` is intentionally fail-safe while the baseline is incomplete. It reports a notice and skips database integration tests until the canonical baseline file exists at:

`supabase/.clean-install-baseline-ready` (a readiness marker, not an executable migration)

Once that approved baseline exists, CI pins Supabase CLI 3.4.0, starts a disposable local stack, runs `supabase db reset --local --no-seed`, then runs `supabase test db`. It never links to a hosted project and has no production credentials. A failed migration or SQL assertion fails the job.

The gate is not a passing database test. It is a guard against accidentally running an incomplete migration chain as if it were a clean-install baseline.

## Acceptance criteria

- A brand-new local database can apply every canonical migration in order without manual SQL.
- The resulting schema has the expected 39 public tables and all required non-table objects.
- RLS is enabled on every exposed public table; policies and grants match the approved workspace/owner model.
- Both approved provenance exceptions remain explicitly labelled.
- No illustrative/demo records are inserted by schema migrations.
- No production secrets, database URLs, or project credentials are present in CI.
- `supabase test db` passes on the disposable database.
- A schema-diff review shows no unexplained drift against the production catalog.


## Semantic baseline verification path

A separate workflow, `.github/workflows/database-semantic-baseline.yml`, starts a fresh local Supabase stack, applies the combined 39-table semantic SQL artifact directly with `psql`, then runs the pgTAP contract. This proves (when the workflow passes) that the catalog-derived schema can be applied to a clean Supabase database. It is deliberately separate from the migration-chain workflow below: it does not replay the 24 historical remote versions and does not authorize adding the readiness marker.

The original `database-clean-install.yml` remains gated until one canonical timestamped migration chain or an approved squash/adoption plan replaces the mixed Drizzle/Supabase source streams. Do not confuse a passing semantic-baseline workflow with a passing migration-history clean install.
