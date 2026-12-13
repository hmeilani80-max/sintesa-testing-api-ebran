-- Durable cross-module archive storage. Shared workspace: authenticated members can read/write all archive records.
create table if not exists public.arsip_items (
  id text primary key,
  title text not null check (length(btrim(title)) > 0),
  jenis text not null,
  label text not null,
  modul text not null,
  reference_id text,
  owner_name text not null default '',
  unit_name text not null default '',
  classification text not null check (classification in ('Internal', 'Terbatas', 'Rahasia')),
  snapshot jsonb not null check (jsonb_typeof(snapshot) = 'object'),
  created_by uuid references auth.users(id) on delete set null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  search_document tsvector generated always as (
    setweight(to_tsvector('simple', coalesce(title, '')), 'A') ||
    setweight(to_tsvector('simple', coalesce(label, '') || ' ' || coalesce(modul, '') || ' ' || coalesce(jenis, '')), 'B') ||
    setweight(to_tsvector('simple', coalesce(snapshot->>'snippet', '') || ' ' || coalesce(snapshot->>'content', '')), 'C')
  ) stored
);

create index if not exists arsip_items_updated_idx on public.arsip_items(updated_at desc);
create index if not exists arsip_items_module_idx on public.arsip_items(modul, created_at desc);
create index if not exists arsip_items_search_idx on public.arsip_items using gin(search_document);

alter table public.arsip_items enable row level security;
drop policy if exists arsip_items_team_access on public.arsip_items;
create policy arsip_items_team_access
  on public.arsip_items for all to authenticated
  using (true)
  with check (true);

revoke all on public.arsip_items from anon;
grant select, insert, update, delete on public.arsip_items to authenticated;
grant all on public.arsip_items to service_role;
