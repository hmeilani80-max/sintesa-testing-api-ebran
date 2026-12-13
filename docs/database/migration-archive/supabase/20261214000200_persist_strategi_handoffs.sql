-- Atomic relational handoff from Strategi to Aksi. Runs as the caller and remains subject to RLS.
create or replace function public.persist_strategi_handoff(
  p_strategy_slug text,
  p_tasks jsonb,
  p_metadata jsonb default '{}'::jsonb
) returns void
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_strategy_id uuid;
begin
  if auth.uid() is null then
    raise exception 'authentication required';
  end if;
  if jsonb_typeof(coalesce(p_tasks, '[]'::jsonb)) <> 'array' then
    raise exception 'tasks must be a JSON array';
  end if;

  update public.strategi_strategies
     set status = 'Diteruskan ke Aksi',
         updated_by = auth.uid(),
         updated_at = now()
   where slug = p_strategy_slug
   returning id into v_strategy_id;

  if v_strategy_id is null then
    raise exception 'strategy not found';
  end if;

  insert into public.strategi_action_handoffs
    (strategy_id, target_module, tasks, handoff_status, created_by, metadata)
  values
    (v_strategy_id, 'aksi', coalesce(p_tasks, '[]'::jsonb), 'Diteruskan',
     auth.uid(), coalesce(p_metadata, '{}'::jsonb));
end;
$$;

revoke all on function public.persist_strategi_handoff(text, jsonb, jsonb) from public, anon;
grant execute on function public.persist_strategi_handoff(text, jsonb, jsonb) to authenticated;
