# Supabase–Drizzle Migration Reconciliation Audit

**Audit date:** 2026-12-14  
**Repository:** `hmeilani80-max/sintesa-testing-api-ebran`  
**Audited branch/base:** `main` at `c8b1808138bb0e8f950094464f58b7e7202d26c5`  
**Supabase project:** `kaafosgeoxcqeidtzblq` (`Sintesa Real Supabase`)  
**Mode:** Read-only. No SQL DDL/DML, migration, seed, RLS, or secret changes were executed.

## Executive finding

The repository currently contains two migration histories that are not mutually authoritative:

- Supabase CLI directory: 17 SQL files under `supabase/migrations/`.
- Legacy Drizzle directory: 10 SQL files under `drizzle/migrations/`.
- Drizzle journal: only 2 entries (`0000`, `0001`), with 2 snapshots.
- Remote Supabase migration ledger: 24 recorded entries in `supabase_migrations.schema_migrations`.

The remote ledger is the only migration ledger observed in the connected database. No Drizzle migration ledger table was found in the inspected schemas. Drizzle configuration still points to `LOVABLE_DB_MIGRATION_URL`; it is not an independently reconciled migration authority.

**Recommendation:** adopt Supabase CLI migrations as the sole forward migration mechanism after a complete reconciliation. Retain Drizzle SQL and metadata as historical evidence until their content and dependencies are mapped; do not delete them or run `drizzle-kit migrate` as part of the transition.

## Evidence inventory

| Evidence | Observed |
|---|---:|
| Public tables | 39 |
| Remote Supabase migration ledger entries | 24 |
| Supabase migration SQL files in GitHub | 17 |
| Drizzle SQL files in GitHub | 10 |
| Drizzle journal entries | 2 |
| Drizzle snapshots | 2 |
| Drizzle ledger tables found | 0 |
| Tables in `supabase_migrations` schema | 1 (`schema_migrations`) |

The repository tree at the audited main commit contains no tracked root `.env`; `.env.example` remains. This is a repository-tree observation, not proof that historical Git objects or external secret stores are clean.

### Remote ledger (24)

The following names and versions were returned by the connected Supabase migration listing:

| Remote version | Recorded migration name |
|---|---|
| 20261009100404 | 0000_create_app_state |
| 20261010014826 | create_production_frontend_snapshot_imports |
| 20261010043049 | create_situasi_system_findings |
| 20261010043655 | situasi_all_pages_relational_data |
| 20261010045225 | situasi_summary_exploration_seed_data |
| 20261010100359 | situasi_schema_audit_relationships |
| 20261010105852 | menu_strategi_relational_schema |
| 20261011152000 | menu_produksi_relational_schema |
| 20261011175954 | produksi_approval_event_keys |
| 20261011221351 | produksi_server_transactions |
| 20261025210937 | create_production_prompt_templates |
| 20261025233436 | add_social_distribution_prompt |
| 20261026025520 | create_social_campaign_relational_tables |
| 20261126180943 | add_atomic_social_campaign_persistence |
| 20261126182359 | situasi_ews_evidence_engine_and_rls |
| 20261126182638 | allow_critical_system_finding_risk |
| 20261126183019 | clear_stale_situasi_risk_flags |
| 20261126183306 | enable_situasi_ews_realtime |
| 20261126183742 | enrich_situasi_risk_profile_dimensions |
| 20261126183837 | avoid_false_growth_when_baseline_missing |
| 20261126202344 | add_situasi_rss_ingestion |
| 20261126204320 | add_situasi_apify_ingestion |
| 20261126204348 | enable_situasi_apify_realtime |
| 20261127000800 | enforce_social_campaign_child_ownership |

### Supabase CLI files (17)

| Local file | Ledger comparison |
|---|---|
| `20261026000100_create_production_prompt_templates.sql` | Similar subject to remote `create_production_prompt_templates`; version differs. Content equivalence not yet proven. |
| `20261026000200_add_social_distribution_prompt.sql` | Similar subject to remote `add_social_distribution_prompt`; version differs. Content equivalence not yet proven. |
| `20261026025520_create_social_campaign_relational_tables.sql` | Exact version and name match in remote ledger. |
| `20261127000800_enforce_social_campaign_child_ownership.sql` | Exact version and name match in remote ledger. |
| `20261127002000_add_atomic_social_campaign_persistence.sql` | Similar subject to remote `add_atomic_social_campaign_persistence`; version differs. Content equivalence not yet proven. |
| `20261127010000_situasi_ews_evidence_engine.sql` | Similar subject to remote `situasi_ews_evidence_engine_and_rls`; version/name differ. Content equivalence not yet proven. |
| `20261127010100_clear_stale_situasi_risk_flags.sql` | Similar subject to remote `clear_stale_situasi_risk_flags`; version differs. |
| `20261127010200_enable_situasi_ews_realtime.sql` | Similar subject to remote `enable_situasi_ews_realtime`; version differs. |
| `20261127010300_enrich_situasi_risk_profile_dimensions.sql` | Similar subject to remote `enrich_situasi_risk_profile_dimensions`; version differs. |
| `20261127010400_avoid_false_growth_when_baseline_missing.sql` | Similar subject to remote `avoid_false_growth_when_baseline_missing`; version differs. |
| `20261127020000_add_situasi_rss_ingestion.sql` | Similar subject to remote `add_situasi_rss_ingestion`; version differs. |
| `20261127030000_add_situasi_apify_ingestion.sql` | Similar subject to remote `add_situasi_apify_ingestion`; version differs. |
| `20261127030100_enable_situasi_apify_realtime.sql` | Similar subject to remote `enable_situasi_apify_realtime`; version differs. |
| `20261202000100_expand_situasi_topic_taxonomy.sql` | No same-named remote ledger entry observed. |
| `20261214000100_create_arsip_items.sql` | No same-named remote ledger entry observed; live table `arsip_items` was not found. |
| `20261214000200_persist_strategi_handoffs.sql` | No same-named remote ledger entry observed; live table `strategi_action_handoffs` was found. Presence alone does not prove migration identity. |
| `20261214000300_social_distribution_shared_workspace.sql` | No same-named remote ledger entry observed; not applied as part of this audit. |

Only two files have exact version/name matches. Matching subject names are not evidence that SQL contents are identical. A full historical source comparison is required before any migration is marked as reconciled.

### Drizzle SQL files (10)

- `0000_create_app_state.sql`
- `0001_app_state_authenticated_only.sql`
- `0002_create_production_snapshot_imports.sql`
- `0003_create_situasi_system_findings.sql`
- `0004_situasi_all_pages_relational_data.sql`
- `0005_situasi_schema_audit_relationships.sql`
- `0006_menu_strategi_relational_schema.sql`
- `0007_menu_produksi_relational_schema.sql`
- `0008_produksi_approval_event_keys.sql`
- `0009_produksi_server_transactions.sql`

Drizzle's `_journal.json` has only two entries: `0000_create_app_state` and `0001_app_state_authenticated_only`. The remaining eight SQL files have no corresponding journal entries. Remote ledger names broadly correspond to several later Drizzle SQL filenames, but their exact SQL and execution provenance have not been established.

Notably, remote ledger has no separate `0001_app_state_authenticated_only` entry. The current evidence cannot determine whether its effect was manually applied, folded into another migration, or never applied.

## Risk findings

### R1 — Migration version collision / replay risk

Many local Supabase migration filenames use versions different from the remote ledger versions even where the names describe similar changes. A future `supabase db push` may therefore propose operations already present in the remote schema. Do not run it until content-level reconciliation and a reviewed migration plan are complete.

### R2 — Drizzle journal is incomplete

The journal only records 2 of 10 SQL files. The Drizzle configuration uses `LOVABLE_DB_MIGRATION_URL`. There is no observed Drizzle ledger in the connected database. Do not run Drizzle migrations against production.

### R3 — Historical SQL includes example data

`drizzle/migrations/0003_create_situasi_system_findings.sql` creates the findings table and also inserts four hard-coded sample findings with synthetic volumes, actor counts, growth figures, and narratives. This is incompatible with the operational requirement that Situasi findings be derived from collector evidence. The schema DDL and sample seed must be separated in any reconstruction; sample inserts must not enter the production migration chain.

### R4 — Current schema state is not equivalent to migration provenance

Read-only checks observed 39 public tables, 3 rows in `app_state`, and zero rows in `situasi_system_findings`, `strategi_strategies`, and `social_campaigns`. The table `strategi_action_handoffs` exists; `arsip_items` does not. These observations are point-in-time schema/data checks, not proof of which historical SQL produced the current schema.

### R5 — Environment cleanup is not historical secret eradication

The current main tree contains `.env.example`, not a tracked root `.env`. Prior audit found no service-role key or database password in the inspected historical revisions, but this does not establish that all repository history, GitHub Actions, Vercel, Apify, or external stores are free of exposed secrets. No secret values were retrieved or changed in this audit.

## Reconciliation plan (no production execution)

1. **Freeze migration execution:** do not run `supabase db push`, `supabase migration repair`, `drizzle-kit migrate`, or hand-written DDL on production during reconciliation.
2. **Recover original SQL provenance:** inspect Git history for each of the 24 remote migration names and map each remote version to its source SQL, including renamed/re-numbered files.
3. **Content-level comparison:** compare normalized SQL and semantic effects, including functions, triggers, policies, grants, indexes, constraints, and seed statements. Record one of: identical, equivalent-but-different, partial, divergent, absent, or unknown.
4. **Schema drift inventory:** compare the live catalog against the intended schema from the recovered migrations; inspect definitions, not only object names.
5. **Drizzle disposition:** preserve Drizzle files as historical artifacts; document which SQL was applied and whether it is superseded. Remove Drizzle as an active migration route only after confirming no build or deployment workflow depends on it.
6. **Canonical Supabase chain:** construct a clean, ordered Supabase migration history for new environments. For the existing production database, use a reviewed baseline/repair strategy only after all 24 entries and live definitions are reconciled. Never fabricate ledger rows.
7. **Non-production validation:** apply the reconstructed chain to an isolated disposable Supabase project or local Supabase stack, then run schema assertions and application tests.
8. **Production gate:** provide a separate migration plan and impact report for explicit approval before any production migration or ledger repair.

## Proposed acceptance criteria

- Every remote ledger row maps to a source SQL file or has an explicitly documented unknown provenance.
- Every local SQL file is classified and has a disposition.
- No sample/demo data is in the production migration chain.
- One canonical migration tool is configured and documented.
- A clean database can be built from the canonical chain.
- The existing production schema can be reconciled without destructive or duplicate operations.
- CI validates migrations and application behavior.
- Production remains unchanged until separate approval.

## Audit scope limitations

This audit used the connected Supabase migration listing, read-only catalog/count queries, and the GitHub main-branch tree and selected file contents. It did not retrieve every historical commit/blob for all remote migrations, inspect all function/policy definitions, or inventory Vercel/GitHub/Apify secret names. Those are explicit next-stage tasks, not assumed-complete checks.
