-- Assertions for the two approved semantic provenance exceptions.
-- Run only against a disposable database created from the reconstruction chain.
do $$
declare
  v_definition text;
  v_demo_count bigint;
begin
  select pg_get_constraintdef(c.oid)
    into v_definition
  from pg_constraint c
  where c.conrelid = 'public.situasi_system_findings'::regclass
    and c.conname = 'situasi_system_findings_risk_check';

  if v_definition is null
     or position('Kritis' in v_definition) = 0 then
    raise exception 'Expected risk CHECK to allow Kritis; found: %', v_definition;
  end if;

  select
    (select count(*) from public.situasi_system_findings where slug = 'demonstrasi-nasional')
    + (select count(*) from public.situasi_ews where slug = 'demonstrasi-nasional')
    + (select count(*) from public.situasi_risk_profiles where topic_slug = 'demonstrasi-nasional')
  into v_demo_count;

  if v_demo_count <> 0 then
    raise exception 'Demo seed rows must not be present; found % rows', v_demo_count;
  end if;
end $$;
