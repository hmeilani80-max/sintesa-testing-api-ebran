-- SEMANTIC RECONSTRUCTION — NOT CLAIMED AS ORIGINAL HISTORICAL SQL
-- Remote ledger version: 20261126182638
-- Ledger name: allow_critical_system_finding_risk
--
-- Live catalog inspection on 2026-12-14 confirms the current constraint:
-- risk IS NULL OR risk IN ('Rendah','Sedang','Tinggi','Kritis').
--
-- This is the minimal semantic effect required by the remote ledger entry.
-- Keep it separate from the preceding EWS engine migration when constructing
-- the canonical ordered chain, even though the current checked-in EWS engine
-- file also contains 'Kritis'. This prevents one migration from absorbing
-- the semantic effect of the next ledger version.
--
-- NOT FOR PRODUCTION EXECUTION. This snippet is for the disposable database
-- reconstruction/test branch only, after the full clean-install baseline has
-- been assembled and reviewed.
alter table public.situasi_system_findings
  drop constraint if exists situasi_system_findings_risk_check;

alter table public.situasi_system_findings
  add constraint situasi_system_findings_risk_check
  check (
    risk is null
    or risk = any (array['Rendah', 'Sedang', 'Tinggi', 'Kritis']::text[])
  );
