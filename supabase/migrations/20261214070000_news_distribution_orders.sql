-- Persist News Distribution orders in the shared authenticated workspace.
create table if not exists public.news_distribution_orders (
  id text primary key,
  snapshot jsonb not null check (jsonb_typeof(snapshot) = 'object'),
  updated_by uuid not null default auth.uid() references auth.users(id) on delete restrict,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.news_distribution_orders enable row level security;
revoke all on public.news_distribution_orders from public, anon;
grant select, insert, update on public.news_distribution_orders to authenticated;

drop policy if exists news_distribution_orders_shared_read on public.news_distribution_orders;
create policy news_distribution_orders_shared_read
  on public.news_distribution_orders for select to authenticated
  using (auth.uid() is not null);

drop policy if exists news_distribution_orders_shared_insert on public.news_distribution_orders;
create policy news_distribution_orders_shared_insert
  on public.news_distribution_orders for insert to authenticated
  with check (auth.uid() is not null and updated_by = auth.uid());

drop policy if exists news_distribution_orders_shared_update on public.news_distribution_orders;
create policy news_distribution_orders_shared_update
  on public.news_distribution_orders for update to authenticated
  using (auth.uid() is not null)
  with check (auth.uid() is not null and updated_by = auth.uid());

create index if not exists news_distribution_orders_updated_at_idx
  on public.news_distribution_orders (updated_at desc);

create or replace function public.set_news_distribution_orders_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  new.updated_by := auth.uid();
  return new;
end;
$$;

drop trigger if exists news_distribution_orders_set_updated_at on public.news_distribution_orders;
create trigger news_distribution_orders_set_updated_at
before update on public.news_distribution_orders
for each row execute function public.set_news_distribution_orders_updated_at();

comment on table public.news_distribution_orders is
  'Shared authenticated workspace snapshots for News Distribution orders; no anonymous access.';
