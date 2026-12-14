# P0 production upgrade runbook — ledger, policy, Strategi + Arsip

## Scope and safety boundary

This runbook describes a staged production upgrade for project
`kaafosgeoxcqeidtzblq`. It does not authorize or execute production changes.

The canonical baseline
`20261214000000_canonical_schema_baseline.sql` is a semantic reconstruction
for fresh installs, not historical SQL. **Never execute this baseline against
the existing production database.** Its production use is limited to adopting
its migration version in the ledger after a complete read-only catalog match.

The production preflight found 24 historical ledger entries (22 mapped to
archived SQL; two approved provenance exceptions), 39 public tables with RLS,
and 71 policies versus 59 in the canonical baseline. The 14 extra
`situasi_authenticated_access` policies are an audited legacy set:
12 duplicate canonical access policies and two replacements for the missing
named policies on `situasi_topic_monitoring` and `situasi_topics`.
Their historical provenance is unverified; do not attribute them to a known
migration.

No stage below changes unrelated grants, the 11 tables with observed direct
`anon` grants, or the broad `authenticated` TRUNCATE privileges. Grant
hardening is a separate security change requiring its own review and approval.

## Canonical migration sequence

The only approved order for this upgrade is:

| Order | Version | File | Purpose |
|---|---|---|---|
| 0 | 24 historical versions through `20261127000800` | `docs/database/migration-archive/` | Preserve existing ledger and provenance; no replay |
| 1 | `20261214000000` | `20261214000000_canonical_schema_baseline.sql` | Ledger adoption only; **do not execute SQL** |
| 2 | `20261214050000` | `20261214050000_normalize_situasi_policy_names.sql` | Normalize the audited 14 generic policies to canonical names |
| 3 | `20261215000100` | `20261215000100_versioned_strategi_action_handoffs.sql` | Versioned Strategi save, idempotent handoff, Produksi provenance |
| 4 | `20261216000000` | `20261216000000_arsip_items_persistence_upgrade.sql` | Arsip metadata/snapshot table, indexes, grants and RLS |

The timestamp of the policy migration deliberately falls after the baseline
ledger version and before the Handoff and Arsip migrations. Do not rename or
reorder these files after any version has been recorded in a database ledger.

The 24 existing ledger versions remain historical records. Their provenance
reconciliation is:
- 22 versions mapped to archived source SQL.
- `20261010045225`: approved exception — no demo seed SQL existed.
- `20261126182638`: approved exception — semantic reconstruction of the
  `Kritis CHECK`, not a claim that original historical SQL was recovered.

The additional Drizzle archive file `0001_app_state_authenticated_only.sql`
and the four unledgered archived SQL files are not entries in the 24-version
production ledger. Do not invent ledger versions for them or include them in
this adoption.

## Stage 0 — recovery checkpoint and fresh read-only preflight

Approval required: **yes, separately**.

1. Confirm the linked project ref is exactly `kaafosgeoxcqeidtzblq`.
2. Confirm project health and migration ledger. The historical ledger must
   still contain the same 24 versions, ending at `20261127000800`.
3. Take a fresh recoverable backup/PITR checkpoint and confirm the restore
   point is visible before any write.
4. Capture before-state catalog output: tables/columns, constraints, indexes,
   routines, triggers, RLS flags, policy definitions, grants, and migration
   ledger.
5. Recheck row counts for `strategi_strategies`,
   `strategi_strategy_versions`, `strategi_action_handoffs`, and
   `production_items`. The prior preflight saw zero rows, but those counts
   are not a substitute for a fresh check.
6. Confirm `arsip_items` is still absent.
7. Recheck the exact 14 generic policies and the two missing canonical names.
   Abort if the policy set or definitions changed.
8. Confirm every canonical baseline schema object still matches production,
   and that the only policy deltas are exactly the 14 audited generic policies
   plus the two missing canonical topic names described above. Do not repair
   the baseline ledger if any other object or policy definition differs.

Verification gate: attach the before-state report and backup/PITR checkpoint
identifier. No SQL is executed in this stage.

## Stage 1 — canonical baseline ledger adoption (ledger-only)

Approval required: **yes, separately**.

The baseline SQL must not be run. After Stage 0 passes, record only version
`20261214000000` as already applied using the Supabase migration-repair
workflow (for example, the linked-project
`supabase migration repair 20261214000000 --status applied` command, after
checking the installed CLI help and linked project).

Verify immediately:
- The ledger contains `20261214000000` exactly once with applied status.
- All 24 historical entries remain unchanged.
- No baseline DDL was executed and no table, row, grant, policy, or function
  changed as a side effect of ledger adoption.

If the ledger already contains this version, do not repair it again; inspect
the recorded status and reconcile rather than forcing it.

## Stage 2 — normalize Situasi policy names

Approval required: **yes, separately**.

Apply only
`supabase/migrations/20261214050000_normalize_situasi_policy_names.sql`.
The migration is transactional and supports exactly two known states:
(a) the audited production drift state, with the exact 14 generic policies,
12 matching canonical policies, and the two missing topic policy names; or
(b) a clean canonical install, with all 14 canonical policies and no generic
policy, where it is a no-op. Any partial or unexpected policy state fails
closed. In the production-drift path it creates the two named canonical
policies before dropping the 14 generic policies. It changes no grants,
table rows, or RLS enablement.

Verify before recording the version as applied:
- Exactly 59 policies exist in `public`.
- No `situasi_authenticated_access` policy remains.
- Both canonical topic policies have `PERMISSIVE / ALL / authenticated /
  USING true / WITH CHECK true`.
- RLS remains enabled on all 39 public tables.
- No grants changed.

Then record version `20261214050000` as applied using the migration-repair
workflow. The semantic-baseline CI recreates the audited 71-policy legacy
state using the disposable-only fixture
`supabase/fixtures/situasi_policy_legacy_state.sql`, applies this migration,
and runs `supabase/tests/situasi_policy_normalization.test.sql`. The clean
install workflow also applies the migration against an already-canonical
baseline to verify the no-op path. Neither fixture nor CI connects to
production.

## Stage 3 — Strategi/Handoff forward migration

Approval required: **yes, separately**.

Apply only
`20261215000100_versioned_strategi_action_handoffs.sql`. Do not bundle it
with policy normalization or Arsip. It adds a nullable idempotency key,
assigns deterministic legacy keys to existing rows, then enforces uniqueness;
adds two RPCs and Produksi provenance columns/constraints/trigger.

Before execution, recheck all relevant tables, constraints, RPC names, trigger
names, and row counts. Abort on partial or conflicting objects. After
execution, verify RPC signatures and grants, unique constraint, provenance
columns, trigger, and unchanged pre-existing row counts/payloads. Then record
version `20261215000100` as applied.

## Stage 4 — Arsip forward migration

Approval required: **yes, separately**.

Apply only
`20261216000000_arsip_items_persistence_upgrade.sql`. Verify the table has
the complete 13-column repository contract, all three indexes, RLS, the
authenticated workspace policy, and expected grants. Confirm there was no
pre-existing table or data to overwrite. Then record version
`20261216000000` as applied.

This migration persists metadata and JSON snapshots only. It does not store
uploaded binary file bytes; Storage integration remains separate.

## CLI ordering and the no-blind-push rule

After baseline ledger adoption, a dry-run may list exactly these three pending
versions, in this order:
1. `20261214050000`
2. `20261215000100`
3. `20261216000000`

A dry-run listing those versions is expected. Any other pending migration,
especially `20261214000000`, is a stop condition. **Do not run
`supabase db push` blindly**: it may apply all pending migrations in one
operation and bypass the separate approval gates above.

For separately approved execution, apply the exact committed SQL file for
one version at a time (for example, with `psql --set ON_ERROR_STOP=1
--file <migration-file>` against the confirmed linked project), verify its
postconditions, then record that exact version as applied with
`supabase migration repair <version> --status applied` before moving to the
next stage. This is a controlled exception to ordinary `db push` deployment
because this upgrade requires separate approval gates; do not run ad-hoc SQL
or use this path without a reviewed backup and exact file checksum. Confirm
the installed CLI syntax with `supabase migration repair --help`. Re-run the
dry-run after each ledger recording; the remaining pending list must be the
exact suffix of the sequence above.

## Rollback and recovery plan

- **Before any write:** stop if backup/PITR restore point or catalog snapshot
  is missing. Restore readiness must be confirmed, not assumed.
- **Ledger adoption:** it changes migration metadata only. If the baseline
  version was incorrectly recorded, stop and inspect; only reverse that
  ledger entry after confirming no dependent forward migration was applied.
  Never compensate by executing baseline SQL.
- **Policy normalization:** the migration is one transaction. A failure before
  commit rolls back all policy changes. After commit, the semantic rollback
  (only with separate approval) is to recreate the 14 generic policies with
  their audited `FOR ALL TO authenticated USING (true) WITH CHECK (true)`
  definitions, verify all 14 exist, then drop the two canonical topic policy
  names. This restores the former 71-policy naming state without changing
  effective authenticated access. Prefer a forward repair if any unexpected
  policy state exists.
- **Strategi/Handoff:** do not automatically drop columns, constraints, or
  functions after data has been written. Preserve rows and payloads; use a
  reviewed forward fix. A point-in-time restore is the recovery path only
  when the database itself is damaged and the restore impact is approved.
- **Arsip:** do not drop the table after users may have saved items. Preserve
  snapshots and use a reviewed forward fix. A PITR restore is a last resort
  with explicit approval and a documented data-loss window.
- Never combine schema rollback with an application rollback without checking
  which application version is compatible with the restored schema.

## Stage 5 — application regression and deployment

Approval required: **yes, separately**.

Run disposable clean-install and semantic-baseline CI, pgTAP catalog tests,
then application tests for Strategi save/versioning, duplicate handoff,
Produksi provenance, and Arsip save/reload/update. Production deployment is a
separate decision after database postconditions and application acceptance
criteria pass.

## Explicitly out of scope

- No production SQL, migration repair, data backfill, deployment, or secret
  changes are authorized by this runbook.
- No changes to the 11 tables with observed direct `anon` grants or the
  authenticated `TRUNCATE` privileges.
- No changes to the 24 historical migration SQL files or the two approved
  provenance exceptions.
