# Situasi catalog reconstruction and 24-migration provenance map

Read-only production catalog observed 2026-12-14 for project `kaafosgeoxcqeidtzblq`. The companion SQL is a semantic reconstruction, not historical SQL recovered from Git and not yet an executable canonical migration.

## Production evidence

The companion file reconstructs all 22 `public.situasi_*` tables from catalog columns/defaults/generated expressions, constraints, indexes, policies, functions, grants, triggers and Realtime membership. It contains no data writes. It consolidates duplicate equivalent permissive policies to one effective policy.

## Drizzle files (10)

| File | Schema | Demo seed | Backfill | Normalization |
|---|---|---|---|---|
| 0000_create_app_state.sql | app_state, grants, RLS, policies | — | — | — |
| 0001_app_state_authenticated_only.sql | grants/policies | — | — | — |
| 0002_create_production_snapshot_imports.sql | snapshot-import table/index/RLS | — | — | — |
| 0003_create_situasi_system_findings.sql | findings table/index/RLS | 4 illustrative findings | — | — |
| 0004_situasi_all_pages_relational_data.sql | indexes/RLS/grants/policies | risk-profile and EWS demo rows | — | — |
| 0005_situasi_schema_audit_relationships.sql | FK/indexes | — | — | — |
| 0006_menu_strategi_relational_schema.sql | 6 Strategi tables/indexes/RLS | — | app_state strategies + initial versions | — |
| 0007_menu_produksi_relational_schema.sql | 3 Produksi tables/indexes/RLS | — | app_state productions, versions, approvals | — |
| 0008_produksi_approval_event_keys.sql | — | — | — | UPDATE event_key |
| 0009_produksi_server_transactions.sql | production_save_item RPC/grants | — | — | — |

## Supabase files (17)

| File | Remote mapping | Classification |
|---|---|---|
| 20261026000100_create_production_prompt_templates.sql | #11 | table/RLS/policy + five prompt configuration rows |
| 20261026000200_add_social_distribution_prompt.sql | #12 | CHECK changes + one prompt configuration row |
| 20261026025520_create_social_campaign_relational_tables.sql | #13 | social tables/indexes/owner policies |
| 20261127000800_enforce_social_campaign_child_ownership.sql | #24 | composite owner FK/unique constraints |
| 20261127002000_add_atomic_social_campaign_persistence.sql | #14 | RPC/grants |
| 20261127010000_situasi_ews_evidence_engine.sql | #15 | EWS columns/checks/FKs/indexes/RLS/functions/trigger; also one-time recalculation DO block |
| 20261127010100_clear_stale_situasi_risk_flags.sql | #17 | trigger/function plus UPDATE re-evaluation |
| 20261127010200_enable_situasi_ews_realtime.sql | #18 | Realtime publication |
| 20261127010300_enrich_situasi_risk_profile_dimensions.sql | #19 | function replacement |
| 20261127010400_avoid_false_growth_when_baseline_missing.sql | #20 | function replacement |
| 20261127020000_add_situasi_rss_ingestion.sql | #21 | RSS unique index, run table, RPC/grants |
| 20261127030000_add_situasi_apify_ingestion.sql | #22 | Apify run/raw tables, indexes, RLS, RPC/grants |
| 20261127030100_enable_situasi_apify_realtime.sql | #23 | Realtime publication |
| 20261202000100_expand_situasi_topic_taxonomy.sql | none | local-only taxonomy configuration rows; data seed, not DDL |
| 20261214000100_create_arsip_items.sql | none | local-only table/index/RLS |
| 20261214000200_persist_strategi_handoffs.sql | none | local-only RPC/grant |
| 20261214000300_social_distribution_shared_workspace.sql | none | local-only social uniqueness/trigger/policy/RPC changes |

## Remote 24-entry ledger map

1. 20261009100404 `0000_create_app_state` → Drizzle 0000
2. 20261010014826 `create_production_frontend_snapshot_imports` → Drizzle 0002
3. 20261010043049 `create_situasi_system_findings` → Drizzle 0003
4. 20261010043655 `situasi_all_pages_relational_data` → Drizzle 0004
5. 20261010045225 `situasi_summary_exploration_seed_data` → approved semantic exception, no demo seed
6. 20261010100359 `situasi_schema_audit_relationships` → Drizzle 0005
7. 20261010105852 `menu_strategi_relational_schema` → Drizzle 0006
8. 20261011152000 `menu_produksi_relational_schema` → Drizzle 0007
9. 20261011175954 `produksi_approval_event_keys` → Drizzle 0008
10. 20261011221351 `produksi_server_transactions` → Drizzle 0009
11. 20261025210937 `create_production_prompt_templates` → Supabase 20261026000100
12. 20261025233436 `add_social_distribution_prompt` → Supabase 20261026000200
13. 20261026025520 `create_social_campaign_relational_tables` → exact Supabase file
14. 20261126180943 `add_atomic_social_campaign_persistence` → Supabase 20261127002000
15. 20261126182359 `situasi_ews_evidence_engine_and_rls` → Supabase 20261127010000
16. 20261126182638 `allow_critical_system_finding_risk` → approved semantic exception; live CHECK effect verified
17. 20261126183019 `clear_stale_situasi_risk_flags` → Supabase 20261127010100
18. 20261126183306 `enable_situasi_ews_realtime` → Supabase 20261127010200
19. 20261126183742 `enrich_situasi_risk_profile_dimensions` → Supabase 20261127010300
20. 20261126183837 `avoid_false_growth_when_baseline_missing` → Supabase 20261127010400
21. 20261126202344 `add_situasi_rss_ingestion` → Supabase 20261127020000
22. 20261126204320 `add_situasi_apify_ingestion` → Supabase 20261127030000
23. 20261126204348 `enable_situasi_apify_realtime` → Supabase 20261127030100
24. 20261127000800 `enforce_social_campaign_child_ownership` → exact Supabase file

Thus the 10 Drizzle files contain nine sources for remote ledger entries (#1–#4 and #6–#10) plus Drizzle 0001, whose access-policy effect is present in production but has no distinct ledger row. The 17 Supabase files contain 13 sources corresponding to remote entries #11–#15 and #17–#24, plus four local-only files. Remote entries #5 and #16 have no original source SQL and retain their approved semantic provenance-exception labels. The full 24-entry reconciliation is therefore 9 Drizzle sources + 13 Supabase sources + 2 approved semantic exceptions.

## Situasi object details

- 22 tables; 22 constraints sets reconstructed from `pg_constraint`; 22-table column definitions/defaults reconstructed from `pg_attribute`/`pg_attrdef`.
- Non-constraint indexes are taken from `pg_indexes`; PK/UNIQUE backing indexes are generated by constraints.
- Foreign keys observed: account relations/uploads → account profiles; manipulation contents → manipulation patterns; EWS/risk profiles → system findings; EWS history → EWS; topic monitoring → system findings; Apify items → ingestion runs/system findings. Other topic_slug columns are polymorphic/no FK where catalog says none.
- Functions taken verbatim from `pg_get_functiondef`: `refresh_situasi_ews_for_topic`, `handle_situasi_observation_ews`, `clear_stale_situasi_finding_risk`, `ingest_situasi_rss_observation`, `ingest_situasi_apify_observation`.
- Triggers: BEFORE INSERT/UPDATE OF data_quality on findings; AFTER INSERT/UPDATE OF topic_slug, observed_at, actor, sentiment, region/DELETE on observations.
- Realtime: six tables — system_findings, ews, ews_history, risk_profiles, apify_ingestion_runs, apify_items.

## Grants anomaly (preserved, not remediated)

Production ACLs grant `anon` all table privileges on `situasi_rss_ingestion_runs`, `situasi_topic_monitoring`, and `situasi_topics`; `anon` has SELECT/REFERENCES/TRIGGER/TRUNCATE/MAINTAIN on both Apify tables. The policies remain authenticated-only, so RLS has no anon row policy. The semantic SQL reproduces these observed grants for fidelity. Least-privilege revocation should be a separately reviewed/approved change, not silently mixed into this reconstruction.

## Separated SQL artifacts

The four operation classes are now stored separately from the catalog-derived schema SQL:

- `reconstruction/data-operations/demo_seed_only.sql` — Drizzle 0003 and 0004 illustrative seed statements.
- `reconstruction/data-operations/backfill_app_state_only.sql` — Drizzle 0006 Strategi and 0007 Produksi backfill statements.
- `reconstruction/data-operations/normalize_production_event_keys_only.sql` — exact Drizzle 0008 event-key normalization.
- `reconstruction/data-operations/ews_recalculation_only.sql` — one-time EWS recalculation and stale-risk re-evaluation data statements extracted from Supabase #15 and #17.

All four are provenance/audit artifacts under `docs/`, not executable migrations. They require separate review and are excluded from clean-install CI.

## Four-way separation

1. **Schema:** tables, columns, constraints, indexes, RLS, grants, policies, functions, triggers, publications.
2. **Demo seed:** Drizzle 0003's four sample findings and Drizzle 0004's sample risk profile/EWS rows. Exclude from clean-install schema.
3. **Backfill:** Drizzle 0006 strategy/version inserts and 0007 production/version/approval inserts from app_state. Keep in explicit opt-in data migrations.
4. **Normalization:** Drizzle 0008 event_key UPDATE. Keep separately testable.

Prompt-template rows and local-only taxonomy catalog rows are application configuration data, not demo findings or schema. Keep them in explicit config seed files. EWS migration #15's recalculation DO block and #17's UPDATE are data operations that must be separated from pure DDL.

## Canonicalization blockers

- The semantic SQL file is generated from live catalog evidence; it is not a recovered original migration.
- Full 39-table schema and all non-Situasi objects still need the same catalog-vs-Git reconciliation.
- Do not replay Drizzle and Supabase as two independent migration streams.
- Do not include four local-only Supabase migrations in production path until separately approved.
- Do not add the CI readiness marker or claim test pass until a disposable DB applies the final canonical chain and pgTAP tests pass.
- No production DDL/DML, migration push/repair, secret changes, or deployment occurred.


## Non-Situasi catalog reconciliation (read-only, 2026-12-14)

The live catalog confirms 17 non-Situasi tables. Their catalog-derived object inventory is:

| Object | Count |
|---|---:|
| Tables | 17 |
| Columns | 180 |
| Constraints | 92 |
| Indexes (including constraint-backed indexes) | 45 |
| RLS policies | 37 |
| Functions / RPCs | 2 |
| Triggers | 0 |
| Realtime publication members | 0 |
| Tables with RLS disabled | 0 |

The two non-Situasi functions are `production_save_item(jsonb)` and `persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb)`. Their bodies are taken from `pg_get_functiondef`; table columns/defaults, constraints, non-constraint indexes, RLS policies and effective grants are catalog-derived.

The combined file `reconstruction/sintesa_39_table_clean_install_baseline.semantic.sql` now assembles the 17 non-Situasi tables/objects and the 22-table Situasi semantic reconstruction into one ordered schema-only artifact. It creates all non-Situasi tables before adding their constraints, then indexes, RLS/policies, function definitions and function ACLs; the Situasi catalog section follows. It is intentionally under `docs/`, not `supabase/migrations/`, because the historical 24-entry migration chain has not yet been canonicalized.

### Non-Situasi ACL anomaly (preserved, not remediated)

The production catalog grants `anon` all eight table privileges (`DELETE, INSERT, MAINTAIN, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE`) on `production_snapshot_imports` and all five `social_campaign_*` tables. The baseline reproduces those observed grants for fidelity; it does not silently tighten access. The RLS policies remain the row-level boundary. Review least-privilege changes separately before production use.

The disposable baseline workflow `.github/workflows/database-semantic-baseline.yml` starts a fresh local Supabase stack, applies the single semantic baseline with `psql`, and runs the pgTAP contract. This workflow tests the catalog reconstruction from a clean database; it does **not** prove that the existing historical migration chain is canonical or safe to replay. The original `database-clean-install.yml` readiness gate remains in place until migration-history adoption/squash is separately resolved.


The baseline explicitly revokes inherited Supabase default table privileges from `anon`, `authenticated`, `service_role`, and `PUBLIC` on each non-Situasi table before restoring the effective catalog grants. It similarly revokes default function EXECUTE from those roles before restoring the catalog ACL. This is necessary because the production `public` schema has broad default privileges for new tables/functions, while per-object production ACLs are narrower. The six `anon`-granted tables are retained exactly; no `PUBLIC` table grants and no `anon` function grants were observed. Public schema USAGE is a Supabase platform prerequisite and is not recreated by the artifact.

The grant extraction uses PostgreSQL catalog ACL expansion (`aclexplode(relacl)`), not only `information_schema.role_table_grants`, because PostgreSQL 17's `MAINTAIN` privilege is not represented in that information-schema view. For non-Situasi tables, the observed direct ACL inventory is 48 `anon` grants (six tables × eight privileges), 136 `authenticated` grants (17 × eight), and 136 `service_role` grants (17 × eight). There are 40 `MAINTAIN` grants across these roles. The pgTAP contract checks the 48 anon and 40 MAINTAIN counts.

The same catalog sweep found no non-Situasi views/materialized views, standalone sequences, user-defined enum/domain/range types, unvalidated constraints, column-specific ACLs, or non-default collations. The public schema contains only the 39 ordinary application tables among its relation kinds. These zero-count findings are now included in the pgTAP contract.
