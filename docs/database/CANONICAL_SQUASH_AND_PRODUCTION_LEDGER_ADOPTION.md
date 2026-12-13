# Canonical Supabase squash baseline and production ledger adoption

Status: implementation branch / CI validation. This document defines the migration model; it does not authorize or perform production ledger changes.

## Canonical migration

- The only active Supabase migration for new installations is `supabase/migrations/20261214000000_canonical_schema_baseline.sql`.
- It is the schema-only 39-table catalog reconstruction observed on 2026-12-14.
- The previous Drizzle and Supabase migration files are preserved byte-for-byte under `docs/database/migration-archive/`; they are audit evidence, not executable migration inputs.
- The 24 historical production ledger versions remain provenance evidence. The two missing-original-SQL entries (#5 and #16) retain their explicit semantic-exception labels.
- The baseline intentionally excludes demo seed, app_state backfills, event-key normalization, EWS recalculation, prompt/taxonomy configuration data, and local-only schema/RPC changes. Those are separate data or forward-migration decisions.
- Production ACL anomalies observed in the catalog are reproduced for fidelity. Least-privilege remediation is a separate change.

## Fresh-install verification

The CI readiness marker enables `.github/workflows/database-clean-install.yml`. On a disposable local Supabase stack it must:

1. start an empty stack;
2. run `supabase db reset --local --no-seed`, applying only the canonical migration;
3. run `supabase test db`, including the 76-assertion catalog contract;
4. stop the disposable stack.

A green run is required before merging this branch. It is not a production test.

## Production ledger adoption — separate, manual, and not yet executed

**Never run `supabase db reset`, `supabase db push`, or `supabase migration up` against production to install this baseline.** Production already has the schema represented by the catalog baseline. Adoption is a migration-ledger-only operation after independent verification; it must not replay DDL.

Required preconditions:

- Take and verify a recoverable production backup.
- Confirm the linked project is exactly `kaafosgeoxcqeidtzblq`.
- Re-run the read-only 39-table catalog comparison and confirm all 76 contract assertions against a safe production read-only connection.
- Review the four local-only migrations below and confirm their effects are either intentionally excluded or handled by separately approved forward migrations.
- Confirm the current remote ledger still contains the expected 24 historical versions listed below. Stop on any unexpected/missing version; do not guess.
- Obtain a separate explicit approval for the production ledger operation.

Expected historical production versions (24):

```text
20261009100404
20261010014826
20261010043049
20261010043655
20261010045225
20261010100359
20261010105852
20261011152000
20261011175954
20261011221351
20261025210937
20261025233436
20261026025520
20261126180943
20261126182359
20261126182638
20261126183019
20261126183306
20261126183742
20261126183837
20261126202344
20261126204320
20261126204348
20261127000800
```

After preconditions and separate approval, the operator should link the project, capture the before-state from `supabase migration list`, then mark the old ledger versions reverted and the canonical baseline applied. Example command sequence (ledger metadata only):

```bash
set -euo pipefail
supabase link --project-ref kaafosgeoxcqeidtzblq

# Verify the linked project and save the before-state before continuing.
supabase migration list

for version in \
  20261009100404 20261010014826 20261010043049 20261010043655 \
  20261010045225 20261010100359 20261010105852 20261011152000 \
  20261011175954 20261011221351 20261025210937 20261025233436 \
  20261026025520 20261126180943 20261126182359 20261126182638 \
  20261126183019 20261126183306 20261126183742 20261126183837 \
  20261126202344 20261126204320 20261126204348 20261127000800
do
  supabase migration repair --status reverted "$version"
done

supabase migration repair --status applied 20261214000000
supabase migration list
supabase db push --dry-run
```

Stop if the final list does not show the canonical version as applied, if any historical version remains unexpectedly active, or if `db push --dry-run` proposes schema changes. Do not follow a failed adoption with `db push`; investigate and reconcile first. This procedure changes only Supabase migration history metadata, not application tables or data.

## Archived/local-only migration inventory

The archived Drizzle chain contains 10 SQL migrations and its metadata snapshots/journal. The archived Supabase directory contains 17 SQL migrations. Of those Supabase files, four had no matching production ledger row and are not silently folded into the canonical baseline:

- `20261202000100_expand_situasi_topic_taxonomy.sql` — taxonomy configuration rows.
- `20261214000100_create_arsip_items.sql` — local-only table/index/RLS.
- `20261214000200_persist_strategi_handoffs.sql` — local-only RPC/grant.
- `20261214000300_social_distribution_shared_workspace.sql` — local-only social uniqueness/trigger/policy/RPC changes.

The original files and Drizzle generator config are retained under `docs/database/migration-archive/`. Any required local-only capability must be reviewed and introduced later as a new forward migration after the canonical baseline, never by restoring the archived chain.
