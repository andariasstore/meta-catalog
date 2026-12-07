-- Meta Product Catalog V1.0 canonical schema.
-- This file is the schema source used by scripts/create_meta_migration.sh.
-- Do not apply this file directly to a hosted database.

create table if not exists public.meta_business_assets (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  business_id text not null unique,
  business_name text not null,
  status text not null default 'active'
    check (status in ('active', 'inactive', 'error')),
  metadata jsonb not null default '{}'::jsonb
    check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint meta_business_assets_one_per_admin unique (owner_user_id),
  constraint meta_business_assets_id_owner_unique unique (id, owner_user_id)
);

create table if not exists public.meta_catalogs (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  business_asset_id uuid not null,
  catalog_id text not null,
  name text not null,
  vertical text not null default 'commerce',
  metadata jsonb not null default '{}'::jsonb
    check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint meta_catalogs_business_owner_fk
    foreign key (business_asset_id, owner_user_id)
    references public.meta_business_assets (id, owner_user_id) on delete cascade,
  constraint meta_catalogs_owner_catalog_unique unique (owner_user_id, catalog_id),
  constraint meta_catalogs_id_owner_unique unique (id, owner_user_id)
);

create table if not exists public.meta_product_items (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  catalog_record_id uuid not null,
  product_item_id text not null,
  retailer_id text not null,
  metadata jsonb not null default '{}'::jsonb
    check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint meta_product_items_catalog_owner_fk
    foreign key (catalog_record_id, owner_user_id)
    references public.meta_catalogs (id, owner_user_id) on delete cascade,
  constraint meta_product_items_catalog_item_unique
    unique (catalog_record_id, product_item_id),
  constraint meta_product_items_catalog_retailer_unique
    unique (catalog_record_id, retailer_id)
);

create table if not exists public.meta_product_feeds (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  catalog_record_id uuid not null,
  feed_id text not null,
  name text not null,
  status text not null default 'unknown'
    check (status in ('unknown', 'active', 'inactive', 'error')),
  metadata jsonb not null default '{}'::jsonb
    check (jsonb_typeof(metadata) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint meta_product_feeds_catalog_owner_fk
    foreign key (catalog_record_id, owner_user_id)
    references public.meta_catalogs (id, owner_user_id) on delete cascade,
  constraint meta_product_feeds_catalog_feed_unique
    unique (catalog_record_id, feed_id)
);

create table if not exists public.meta_api_logs (
  id uuid primary key default gen_random_uuid(),
  owner_user_id uuid not null references auth.users (id) on delete cascade,
  function_name text not null,
  resource_type text,
  resource_id text,
  http_status integer
    check (http_status is null or http_status between 100 and 599),
  meta_error_code text,
  request_id text,
  created_at timestamptz not null default now()
);

create index if not exists meta_catalogs_business_asset_idx
  on public.meta_catalogs (business_asset_id);
create index if not exists meta_product_items_catalog_idx
  on public.meta_product_items (catalog_record_id);
create index if not exists meta_product_feeds_catalog_idx
  on public.meta_product_feeds (catalog_record_id);
create index if not exists meta_api_logs_owner_created_idx
  on public.meta_api_logs (owner_user_id, created_at desc);

alter table public.meta_business_assets enable row level security;
alter table public.meta_catalogs enable row level security;
alter table public.meta_product_items enable row level security;
alter table public.meta_product_feeds enable row level security;
alter table public.meta_api_logs enable row level security;

-- No anonymous access and no direct client-side writes.
revoke all on table
  public.meta_business_assets,
  public.meta_catalogs,
  public.meta_product_items,
  public.meta_product_feeds,
  public.meta_api_logs
from anon, authenticated;

grant select on table
  public.meta_business_assets,
  public.meta_catalogs,
  public.meta_product_items,
  public.meta_product_feeds,
  public.meta_api_logs
to authenticated;

grant all privileges on table
  public.meta_business_assets,
  public.meta_catalogs,
  public.meta_product_items,
  public.meta_product_feeds,
  public.meta_api_logs
to service_role;

create policy meta_business_assets_admin_select
  on public.meta_business_assets
  for select to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() -> 'app_metadata' ->> 'meta_admin') = 'true'
  );

create policy meta_catalogs_admin_select
  on public.meta_catalogs
  for select to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() -> 'app_metadata' ->> 'meta_admin') = 'true'
  );

create policy meta_product_items_admin_select
  on public.meta_product_items
  for select to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() -> 'app_metadata' ->> 'meta_admin') = 'true'
  );

create policy meta_product_feeds_admin_select
  on public.meta_product_feeds
  for select to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() -> 'app_metadata' ->> 'meta_admin') = 'true'
  );

create policy meta_api_logs_admin_select
  on public.meta_api_logs
  for select to authenticated
  using (
    owner_user_id = (select auth.uid())
    and (select auth.jwt() -> 'app_metadata' ->> 'meta_admin') = 'true'
  );
