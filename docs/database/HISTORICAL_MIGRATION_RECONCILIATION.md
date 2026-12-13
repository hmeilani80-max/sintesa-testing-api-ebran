# Historical migration reconciliation

Status: read-only reconciliation completed on 2026-12-14. This document records the production ledger observed in Supabase project `kaafosgeoxcqeidtzblq`, the historical source artifacts retained in Git, and the canonical-baseline treatment. It does not authorize or perform a production ledger repair.

## Reconciliation result

- Production ledger: exactly 24 historical versions; all 24 expected versions were present on 2026-12-14.
- Historical artifacts preserved in Git: 17 Supabase SQL files, 10 Drizzle SQL files, 3 Drizzle metadata files, and the archived Drizzle config.
- A Git blob comparison against pre-squash commit `4d57e8d98df614fe5072ade23a77dd3a1e941f65` confirmed all 31 archived files are byte-identical to their pre-squash originals.
- Of the 24 production ledger rows, 22 have a corresponding archived SQL source artifact; versions #5 and #16 remain explicit provenance exceptions.
- The Drizzle artifact `0001_app_state_authenticated_only.sql` is retained, and its effect is represented in the observed production ACLs, but it has no separate production ledger row.
- Four Supabase SQL files are local-only proposals and have no matching production ledger row. They remain archived and excluded from the canonical baseline.
- The canonical baseline is a semantic catalog reconstruction, not a claim that the historical migration files were replayed or recovered verbatim.

## Production ledger mapping

The archive filenames are historical Git artifact names. Where the filename timestamp differs from the production ledger version, the mapping below is by migration name and observed effect, not by assuming the two timestamps are interchangeable.

| # | Production ledger version | Production ledger name | Archived source artifact / disposition |
|---:|---|---|---|
| 1 | `20261009100404` | `create_app_state` | `drizzle/migrations/0000_create_app_state.sql` |
| 2 | `20261010014826` | `create_production_frontend_snapshot_imports` | `drizzle/migrations/0002_create_production_snapshot_imports.sql` |
| 3 | `20261010043049` | `create_situasi_system_findings` | `drizzle/migrations/0003_create_situasi_system_findings.sql` |
| 4 | `20261010043655` | `situasi_all_pages_relational_data` | `drizzle/migrations/0004_situasi_all_pages_relational_data.sql` |
| 5 | `20261010045225` | `situasi_summary_exploration_seed_data` | **Provenance exception.** Original SQL not recovered. No illustrative demo seed is included in the baseline. |
| 6 | `20261010100359` | `situasi_schema_audit_relationships` | `drizzle/migrations/0005_situasi_schema_audit_relationships.sql` |
| 7 | `20261010105852` | `menu_strategi_relational_schema` | `drizzle/migrations/0006_menu_strategi_relational_schema.sql` |
| 8 | `20261011152000` | `menu_produksi_relational_schema` | `drizzle/migrations/0007_menu_produksi_relational_schema.sql` |
| 9 | `20261011175954` | `produksi_approval_event_keys` | `drizzle/migrations/0008_produksi_approval_event_keys.sql` |
| 10 | `20261011221351` | `produksi_server_transactions` | `drizzle/migrations/0009_produksi_server_transactions.sql` |
| 11 | `20261025210937` | `create_production_prompt_templates` | `supabase/migrations/20261026000100_create_production_prompt_templates.sql` |
| 12 | `20261025233436` | `add_social_distribution_prompt` | `supabase/migrations/20261026000200_add_social_distribution_prompt.sql` |
| 13 | `20261026025520` | `create_social_campaign_relational_tables` | `supabase/migrations/20261026025520_create_social_campaign_relational_tables.sql` |
| 14 | `20261126180943` | `add_atomic_social_campaign_persistence` | `supabase/migrations/20261127002000_add_atomic_social_campaign_persistence.sql` |
| 15 | `20261126182359` | `situasi_ews_evidence_engine_and_rls` | `supabase/migrations/20261127010000_situasi_ews_evidence_engine.sql` |
| 16 | `20261126182638` | `allow_critical_system_finding_risk` | **Provenance exception.** Original SQL not recovered. Canonical baseline reconstructs the observed CHECK constraint permitting `Kritis`. |
| 17 | `20261126183019` | `clear_stale_situasi_risk_flags` | `supabase/migrations/20261127010100_clear_stale_situasi_risk_flags.sql` |
| 18 | `20261126183306` | `enable_situasi_ews_realtime` | `supabase/migrations/20261127010200_enable_situasi_ews_realtime.sql` |
| 19 | `20261126183742` | `enrich_situasi_risk_profile_dimensions` | `supabase/migrations/20261127010300_enrich_situasi_risk_profile_dimensions.sql` |
| 20 | `20261126183837` | `avoid_false_growth_when_baseline_missing` | `supabase/migrations/20261127010400_avoid_false_growth_when_baseline_missing.sql` |
| 21 | `20261126202344` | `add_situasi_rss_ingestion` | `supabase/migrations/20261127020000_add_situasi_rss_ingestion.sql` |
| 22 | `20261126204320` | `add_situasi_apify_ingestion` | `supabase/migrations/20261127030000_add_situasi_apify_ingestion.sql` |
| 23 | `20261126204348` | `enable_situasi_apify_realtime` | `supabase/migrations/20261127030100_enable_situasi_apify_realtime.sql` |
| 24 | `20261127000800` | `enforce_social_campaign_child_ownership` | `supabase/migrations/20261127000800_enforce_social_campaign_child_ownership.sql` |

## Retained artifacts with no separate production ledger row

- `drizzle/migrations/0001_app_state_authenticated_only.sql`: retained as historical Git evidence. Its resulting ACL state is included in the catalog-derived baseline; no distinct production migration version was observed for it.
- Drizzle metadata (`meta/0000_snapshot.json`, `meta/0001_snapshot.json`, `meta/_journal.json`) and `drizzle.config.ts` are retained for provenance and historical tooling context, not as executable migration inputs.

## Local-only Supabase migrations excluded from production reconciliation

| Archived file | Observed status | Treatment |
|---|---|---|
| `20261202000100_expand_situasi_topic_taxonomy.sql` | Taxonomy configuration rows; no production ledger row | Excluded; review configuration/data migration separately. |
| `20261214000100_create_arsip_items.sql` | Local-only table/index/RLS absent from production catalog | Excluded; do not assume Arsip persistence is available in production. |
| `20261214000200_persist_strategi_handoffs.sql` | Local-only RPC/grant absent from production catalog | Excluded. |
| `20261214000300_social_distribution_shared_workspace.sql` | Local-only social uniqueness/trigger/policy/RPC changes absent from production catalog | Excluded. |

## Canonical baseline cross-check against production

Read-only inspection of the live production catalog on 2026-12-14 confirmed the following counts match the canonical contract:

| Catalog property | Production | Canonical contract |
|---|---:|---:|
| Public application tables | 39 | 39 |
| Situasi tables | 22 | 22 |
| Non-Situasi tables | 17 | 17 |
| Situasi constraints | 60 | 60 |
| Situasi non-constraint indexes | 30 | 30 |
| Non-Situasi constraints | 92 | 92 |
| Non-Situasi indexes | 45 | 45 |
| Non-Situasi RLS policies | 37 | 37 |
| Situasi anon RLS policies | 0 | 0 |
| Tables with RLS disabled | 0 | 0 |
| Application RPCs | 2 | 2 |
| Situasi triggers | 2 | 2 |
| Situasi Realtime publication tables | 6 | 6 |
| Non-Situasi anon ACL entries | 48 | 48 |

The clean-install workflow separately applied the canonical migration to a disposable local Supabase stack and passed all 76 pgTAP assertions. These aggregate production catalog checks and disposable clean-install tests are complementary; they are not a production pgTAP run.

## Production adoption remains blocked pending separate approval

No production migration ledger entry has been repaired or changed. Before any ledger-only adoption, re-check the project ref, backup, exact 24-version ledger, all catalog counts, and the four local-only exclusions. Then obtain separate explicit approval. Never replay the canonical baseline DDL on the existing production database.
