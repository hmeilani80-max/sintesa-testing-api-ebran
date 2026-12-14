# Supabase Free Plan: encrypted production database backup

## Purpose and safety boundary

This workflow creates logical exports from the SINTESA production PostgreSQL database, encrypts each export with GPG AES-256, verifies that each encrypted file can be decrypted, removes plaintext files from the runner, and uploads only encrypted files.

It is a **read-only export**. It does not execute SQL against production, apply migrations, modify the migration ledger, change RLS/grants, or deploy the application.

Workflow: `.github/workflows/supabase-production-backup.yml`

- Runs manually with **Actions → Supabase production encrypted backup (Free Plan) → Run workflow**.
- Also runs weekly on Monday at 01:00 WIB.
- Uses Supabase CLI 3.4.0 and the Supabase-aware `db dump` command.
- Produces `roles.sql.gpg`, `schema.sql.gpg`, `data.sql.gpg`, and a checksum manifest.
- Retains the encrypted GitHub Actions artifact for 14 days.

## Required GitHub repository secrets

Before the first run, add these two secrets under **Repository → Settings → Secrets and variables → Actions → New repository secret**.

### `SUPABASE_DB_URL`

Use the production PostgreSQL connection string from Supabase Dashboard → Connect. Prefer the **Session pooler** connection if the direct connection is not reachable from GitHub-hosted runners. Ensure the connection string targets the production project `kaafosgeoxcqeidtzblq`. Do not put this value in a workflow file, issue, PR comment, or chat.

### `BACKUP_ENCRYPTION_PASSPHRASE`

Set a randomly generated passphrase of at least 32 characters. Store the same passphrase in a password manager or another offline secure location. It is required to decrypt every backup. Do not reuse a Supabase password and never commit or paste this passphrase into the repository.

The workflow validates that both secrets exist before connecting. It never prints their values.

## First-run procedure

1. Confirm both secrets are configured.
2. Open the workflow under GitHub Actions and select **Run workflow**.
3. Wait for all steps to complete successfully.
4. Confirm the run contains the artifact named `sintesa-production-db-backup-<run-id>`.
5. Download the artifact and move a copy to private storage controlled by the project owner.
6. Keep the passphrase separately from the encrypted files.
7. Perform a restore rehearsal in a disposable PostgreSQL/Supabase project before relying on the backup for a production recovery.

The artifact is retained for only 14 days. It is a short-term transfer/staging copy, **not a permanent off-site archive**. Download each successful backup to private storage before it expires. Because this repository is public, assume artifact metadata and encrypted artifact bytes may be accessible to repository readers. The SQL exports are encrypted before upload; the decryption passphrase is never stored in the repository.

## What is and is not included

The workflow exports database roles, schema, and data through Supabase CLI. Supabase CLI applies Supabase-specific filtering rather than dumping internal platform schemas indiscriminately.

This is not a complete project backup:

- Supabase Storage object bytes are not included; they require a separate Storage export.
- Edge Function source/deployments, Auth provider configuration, project secrets, API keys, and external service configuration are not included.
- Custom role passwords are not included in Supabase daily/logical database backups and may need to be reset during restoration.
- A successful decryption check verifies encryption integrity and key correctness, **not** that a full restore will succeed.

## Restore rehearsal and production gate

Before any production migration:

1. Download the encrypted artifact and decrypt the three files using the separately stored passphrase.
2. Restore them into an isolated disposable PostgreSQL/Supabase environment using a reviewed restore procedure.
3. Verify schema objects, RLS policies, grants, routines, triggers, and representative row counts.
4. Record the artifact run ID, checksums, restore-rehearsal result, and storage location.
5. Only then consider the separate production migration approval.

Do not use this backup workflow as a reason to bypass the production migration runbook. It does not automatically adopt migration ledger versions and it does not perform a restore.

## Operational limitations

- Weekly schedule is Monday 01:00 WIB; manual dispatch is available at any time.
- GitHub artifact retention is 14 days. The owner must copy each artifact to private off-site storage.
- Artifact size and GitHub Actions storage quotas can limit large exports. A failed artifact upload must be treated as a failed backup.
- A real restore rehearsal is mandatory before calling this a verified recovery backup.
