# P0 production upgrade runbook — Strategi + Arsip

## Scope and safety boundary

This upgrade repairs two confirmed production incompatibilities:

- Strategi already has its three relational tables, but production is missing the
  versioned handoff migration: `idempotency_key`, the two persistence RPCs, and
  Produksi handoff provenance columns/trigger.
- Arsip repository reads and upserts `public.arsip_items`, which is absent in
  production. The new table stores the existing JSON artifact snapshot and
  searchable metadata. It does **not** upload or retain binary file contents.

The canonical baseline migration
`20261214000000_canonical_schema_baseline.sql` is a semantic reconstruction for
fresh installs, not historical SQL. **Never run it against an existing production
database.** This upgrade does not change `app_state`, existing records, RLS for
other modules, or production data snapshots.

## Migration order

1. Reconcile the existing production migration ledger with the canonical baseline.
   The baseline must only be marked as already applied after a read-only catalog
   comparison confirms every object it creates already exists in production.
   Do not mark it applied merely to silence a migration error.
2. Apply the existing `20261215000100_versioned_strategi_action_handoffs.sql`.
   It adds a nullable idempotency key, assigns deterministic `legacy:<uuid>`
   keys to existing handoffs, then enforces NOT NULL/UNIQUE; it adds the RPCs,
   provenance columns, FK, validation constraints, and sync trigger. Existing
   handoff rows and production rows are preserved.
3. Apply `20261216000000_arsip_items_persistence_upgrade.sql`. It creates the
   Arsip table, indexes, grants, and authenticated shared-workspace RLS policy.
   It fails closed if a partial/manual `arsip_items` table is present but lacks
   any required repository column.
4. Run `supabase test db` and verify the post-migration catalog before enabling
   application rollout.

## Production preflight (read-only)

- Confirm project ref is `kaafosgeoxcqeidtzblq` and project is healthy.
- Confirm `strategi_strategies`, `strategi_strategy_versions`, and
  `strategi_action_handoffs` exist with the columns used by the HOF migration.
- Confirm no conflicting `idempotency_key`, named constraints, or trigger
  objects exist with incompatible definitions.
- Confirm the canonical baseline's complete object inventory is already
  represented by production before any migration-ledger repair.
- Take/verify a recoverable database backup and record row counts for the
  Strategi/Handoff/Produksi tables and migration ledger.

## Ledger adoption and deployment gate

The production ledger currently contains older migrations but does not record
the canonical baseline or the HOF migration. Because the baseline is not a
historical migration, do not use ordinary `supabase db push` until ledger
adoption has been reviewed. If and only if the complete baseline comparison
passes, record that baseline as already applied using the Supabase CLI migration
repair workflow, then apply HOF and Arsip migrations in order. Inspect the
dry-run plan first; it must not propose executing the canonical baseline.

No production migration, ledger repair, or deployment is performed by this PR.
Those actions require a separate explicit go-ahead after CI and preflight pass.

## Post-deploy verification

- Strategi: create/update a strategy; confirm one version snapshot is created
  only when content changes; reload and confirm the same row/version.
- Handoff: send identical strategy/version/task payload twice; confirm the same
  handoff ID returns and no duplicate row appears.
- Produksi: create an item from a handoff; confirm `handoff_id`,
  `strategy_version`, and `source_task_ids` are populated from the snapshot.
- Arsip: save one metadata-only item, reload it, update it, and reload again.
  Confirm row count changes by exactly one and snapshot JSON is unchanged.
- Verify authenticated users can read/write the shared workspace; anonymous
  access is denied.
- Confirm uploaded file bytes are not represented as persisted until a separate
  Supabase Storage upload workflow is implemented.
- Record before/after row counts; no existing record may disappear or be
  rewritten by this schema-only migration.
