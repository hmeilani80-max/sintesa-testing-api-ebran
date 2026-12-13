-- OPERATIONAL EWS RE-EVALUATION ONLY — NOT PART OF CLEAN-INSTALL SCHEMA.
-- Extracted data mutations from Supabase migrations 20261127010000 and 20261127010100.
-- These are separate from function/trigger/table DDL and must be reviewed before any execution.

-- One-time recomputation loop from the EWS evidence-engine migration.
do $$
declare f record;
begin
  for f in select slug from public.situasi_system_findings loop
    perform public.refresh_situasi_ews_for_topic(f.slug);
  end loop;
end $$;

-- Explicit re-evaluation UPDATE from the stale-risk guard migration.
-- Re-evaluate existing rows after the guard trigger is installed.
update public.situasi_system_findings set data_quality='insufficient' where data_quality='insufficient';