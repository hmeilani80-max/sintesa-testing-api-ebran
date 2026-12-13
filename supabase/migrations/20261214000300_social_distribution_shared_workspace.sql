-- Shared-workspace access for social distribution.
-- A campaign is globally unique by its stable legacy ID; user_id remains creator attribution.
do $$
begin
  if exists (
    select 1 from public.social_campaigns
    group by legacy_id having count(*) > 1
  ) then
    raise exception 'Cannot enable shared campaigns: duplicate legacy_id values exist. Resolve duplicates first.';
  end if;
end $$;

alter table public.social_campaigns
  add constraint social_campaigns_legacy_id_key unique (legacy_id);

-- Keep creator attribution trustworthy even though authenticated members share write access.
create or replace function public.set_social_workspace_creator()
returns trigger
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_owner uuid;
begin
  if auth.uid() is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if tg_table_name = 'social_campaigns' then
    if tg_op = 'INSERT' then
      new.user_id := auth.uid();
    elsif new.user_id is distinct from old.user_id then
      raise exception 'Campaign creator attribution cannot be changed';
    end if;
    return new;
  end if;

  select user_id into v_owner
  from public.social_campaigns
  where id = new.campaign_id;

  if v_owner is null then
    raise exception 'Campaign not found';
  end if;
  new.user_id := v_owner;
  return new;
end;
$$;

drop trigger if exists social_campaigns_creator_guard on public.social_campaigns;
create trigger social_campaigns_creator_guard
before insert or update on public.social_campaigns
for each row execute function public.set_social_workspace_creator();

drop trigger if exists social_campaign_targets_creator_guard on public.social_campaign_targets;
create trigger social_campaign_targets_creator_guard
before insert or update on public.social_campaign_targets
for each row execute function public.set_social_workspace_creator();

drop trigger if exists social_campaign_posts_creator_guard on public.social_campaign_posts;
create trigger social_campaign_posts_creator_guard
before insert or update on public.social_campaign_posts
for each row execute function public.set_social_workspace_creator();

drop trigger if exists social_campaign_approvals_creator_guard on public.social_campaign_approvals;
create trigger social_campaign_approvals_creator_guard
before insert or update on public.social_campaign_approvals
for each row execute function public.set_social_workspace_creator();

drop trigger if exists social_campaign_history_creator_guard on public.social_campaign_history;
create trigger social_campaign_history_creator_guard
before insert or update on public.social_campaign_history
for each row execute function public.set_social_workspace_creator();

-- Replace per-user policies with authenticated shared-workspace policies.
drop policy if exists social_campaigns_select_own on public.social_campaigns;
drop policy if exists social_campaigns_insert_own on public.social_campaigns;
drop policy if exists social_campaigns_update_own on public.social_campaigns;
drop policy if exists social_campaigns_delete_own on public.social_campaigns;
drop policy if exists social_campaign_targets_select_own on public.social_campaign_targets;
drop policy if exists social_campaign_targets_insert_own on public.social_campaign_targets;
drop policy if exists social_campaign_targets_update_own on public.social_campaign_targets;
drop policy if exists social_campaign_targets_delete_own on public.social_campaign_targets;
drop policy if exists social_campaign_posts_select_own on public.social_campaign_posts;
drop policy if exists social_campaign_posts_insert_own on public.social_campaign_posts;
drop policy if exists social_campaign_posts_update_own on public.social_campaign_posts;
drop policy if exists social_campaign_posts_delete_own on public.social_campaign_posts;
drop policy if exists social_campaign_approvals_select_own on public.social_campaign_approvals;
drop policy if exists social_campaign_approvals_insert_own on public.social_campaign_approvals;
drop policy if exists social_campaign_approvals_update_own on public.social_campaign_approvals;
drop policy if exists social_campaign_approvals_delete_own on public.social_campaign_approvals;
drop policy if exists social_campaign_history_select_own on public.social_campaign_history;
drop policy if exists social_campaign_history_insert_own on public.social_campaign_history;
drop policy if exists social_campaign_history_update_own on public.social_campaign_history;
drop policy if exists social_campaign_history_delete_own on public.social_campaign_history;

create policy social_campaigns_shared_select on public.social_campaigns
  for select to authenticated using (true);
create policy social_campaigns_shared_insert on public.social_campaigns
  for insert to authenticated with check (true);
create policy social_campaigns_shared_update on public.social_campaigns
  for update to authenticated using (true) with check (true);
create policy social_campaigns_shared_delete on public.social_campaigns
  for delete to authenticated using (true);

create policy social_campaign_targets_shared_select on public.social_campaign_targets
  for select to authenticated using (true);
create policy social_campaign_targets_shared_insert on public.social_campaign_targets
  for insert to authenticated with check (true);
create policy social_campaign_targets_shared_update on public.social_campaign_targets
  for update to authenticated using (true) with check (true);
create policy social_campaign_targets_shared_delete on public.social_campaign_targets
  for delete to authenticated using (true);

create policy social_campaign_posts_shared_select on public.social_campaign_posts
  for select to authenticated using (true);
create policy social_campaign_posts_shared_insert on public.social_campaign_posts
  for insert to authenticated with check (true);
create policy social_campaign_posts_shared_update on public.social_campaign_posts
  for update to authenticated using (true) with check (true);
create policy social_campaign_posts_shared_delete on public.social_campaign_posts
  for delete to authenticated using (true);

create policy social_campaign_approvals_shared_select on public.social_campaign_approvals
  for select to authenticated using (true);
create policy social_campaign_approvals_shared_insert on public.social_campaign_approvals
  for insert to authenticated with check (true);
create policy social_campaign_approvals_shared_update on public.social_campaign_approvals
  for update to authenticated using (true) with check (true);
create policy social_campaign_approvals_shared_delete on public.social_campaign_approvals
  for delete to authenticated using (true);

create policy social_campaign_history_shared_select on public.social_campaign_history
  for select to authenticated using (true);
create policy social_campaign_history_shared_insert on public.social_campaign_history
  for insert to authenticated with check (true);
create policy social_campaign_history_shared_update on public.social_campaign_history
  for update to authenticated using (true) with check (true);
create policy social_campaign_history_shared_delete on public.social_campaign_history
  for delete to authenticated using (true);

-- Keep all mutations authenticated; never expose these tables to anonymous callers.
revoke all on public.social_campaigns, public.social_campaign_targets,
  public.social_campaign_posts, public.social_campaign_approvals,
  public.social_campaign_history from anon;
grant select, insert, update, delete on public.social_campaigns,
  public.social_campaign_targets, public.social_campaign_posts,
  public.social_campaign_approvals, public.social_campaign_history to authenticated;

-- Atomic shared save: the first creator remains the attribution owner while any
-- authenticated workspace member can update the campaign and its children.
create or replace function public.persist_social_campaign_atomic(
  p_campaign jsonb,
  p_targets jsonb default '[]'::jsonb,
  p_posts jsonb default '[]'::jsonb,
  p_approvals jsonb default '[]'::jsonb,
  p_history jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security invoker
set search_path = public, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_campaign_id uuid;
  v_campaign_owner uuid;
begin
  if v_user_id is null then
    raise exception 'Authentication required' using errcode = '28000';
  end if;

  if p_campaign is null or jsonb_typeof(p_campaign) <> 'object'
     or nullif(p_campaign->>'id', '') is null
     or nullif(p_campaign->>'name', '') is null then
    raise exception 'Invalid campaign payload' using errcode = '22023';
  end if;

  if jsonb_typeof(coalesce(p_targets,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_posts,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_approvals,'[]'::jsonb)) <> 'array'
     or jsonb_typeof(coalesce(p_history,'[]'::jsonb)) <> 'array' then
    raise exception 'Child payloads must be JSON arrays' using errcode = '22023';
  end if;

  insert into public.social_campaigns (
    user_id, legacy_id, name, status, approval_status, production_id,
    content_ids, purpose, direction, platforms, timing, staggered,
    submitted_by, submitted_at, submitted_day, snapshot, updated_at
  ) values (
    v_user_id, p_campaign->>'id', p_campaign->>'name',
    coalesce(p_campaign->>'status', 'Draft'), p_campaign->>'approval',
    coalesce(p_campaign->>'productionId', ''),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'contentIds','[]'::jsonb))), '{}'),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'purpose','[]'::jsonb))), '{}'),
    coalesce(p_campaign->>'direction', ''),
    coalesce(array(select jsonb_array_elements_text(coalesce(p_campaign->'platforms','[]'::jsonb))), '{}'),
    coalesce(p_campaign->'timing', '{}'::jsonb),
    coalesce((p_campaign->>'staggered')::boolean, true),
    p_campaign->>'submittedBy', p_campaign->>'submittedAt', p_campaign->>'submittedDay',
    p_campaign, now()
  )
  on conflict (legacy_id) do update set
    name=excluded.name, status=excluded.status, approval_status=excluded.approval_status,
    production_id=excluded.production_id, content_ids=excluded.content_ids,
    purpose=excluded.purpose, direction=excluded.direction, platforms=excluded.platforms,
    timing=excluded.timing, staggered=excluded.staggered,
    submitted_by=excluded.submitted_by, submitted_at=excluded.submitted_at,
    submitted_day=excluded.submitted_day, snapshot=excluded.snapshot, updated_at=now()
  returning id, user_id into v_campaign_id, v_campaign_owner;

  delete from public.social_campaign_targets where campaign_id=v_campaign_id;
  delete from public.social_campaign_posts where campaign_id=v_campaign_id;
  delete from public.social_campaign_approvals where campaign_id=v_campaign_id;
  delete from public.social_campaign_history where campaign_id=v_campaign_id;

  insert into public.social_campaign_targets
    (user_id,campaign_id,account_key,platform,handle,snapshot)
  select v_campaign_owner,v_campaign_id,x->>'account_key',
    coalesce(x->>'platform',''),coalesce(x->>'handle',''),coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_targets,'[]'::jsonb)) x;

  insert into public.social_campaign_posts
    (user_id,campaign_id,legacy_post_id,account_key,asset_id,platform,
     scheduled_date,scheduled_time,caption,prep_status,execution_status,
     published_url,error_message,snapshot,updated_at)
  select v_campaign_owner,v_campaign_id,x->>'legacy_post_id',coalesce(x->>'account_key',''),
    coalesce(x->>'asset_id',''),coalesce(x->>'platform',''),
    nullif(x->>'scheduled_date','')::date,nullif(x->>'scheduled_time','')::time,
    coalesce(x->>'caption',''),coalesce(x->>'prep_status','Belum Disiapkan'),
    coalesce(x->>'execution_status','Ready'),x->>'published_url',x->>'error_message',
    coalesce(x->'snapshot','{}'::jsonb),now()
  from jsonb_array_elements(coalesce(p_posts,'[]'::jsonb)) x;

  insert into public.social_campaign_approvals
    (user_id,campaign_id,decision,actor,note,snapshot)
  select v_campaign_owner,v_campaign_id,coalesce(x->>'decision',''),
    coalesce(x->>'actor',''),x->>'note',coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_approvals,'[]'::jsonb)) x;

  insert into public.social_campaign_history
    (user_id,campaign_id,event_text,snapshot)
  select v_campaign_owner,v_campaign_id,coalesce(x->>'event_text',''),
    coalesce(x->'snapshot','{}'::jsonb)
  from jsonb_array_elements(coalesce(p_history,'[]'::jsonb)) x;

  return v_campaign_id;
end;
$$;

revoke all on function public.persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) from public, anon;
grant execute on function public.persist_social_campaign_atomic(jsonb,jsonb,jsonb,jsonb,jsonb) to authenticated;
