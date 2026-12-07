begin;

select plan(10);

select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_business_assets'::regclass and conname = 'meta_business_assets_one_per_admin' and contype = 'u'), 'one Business asset per administrator is enforced');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_business_assets'::regclass and conname = 'meta_business_assets_business_id_key' and contype = 'u'), 'Meta Business ID is unique');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_catalogs'::regclass and conname = 'meta_catalogs_owner_catalog_unique' and contype = 'u'), 'catalog ID is unique per owner');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_catalogs'::regclass and conname = 'meta_catalogs_business_owner_fk' and contype = 'f'), 'catalog owner must match its Business asset owner');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_product_items'::regclass and conname = 'meta_product_items_catalog_item_unique' and contype = 'u'), 'Meta product item ID is unique per catalog');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_product_items'::regclass and conname = 'meta_product_items_catalog_retailer_unique' and contype = 'u'), 'retailer ID is unique per catalog');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_product_items'::regclass and conname = 'meta_product_items_catalog_owner_fk' and contype = 'f'), 'product owner must match its catalog owner');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_product_feeds'::regclass and conname = 'meta_product_feeds_catalog_feed_unique' and contype = 'u'), 'feed ID is unique per catalog');
select ok(exists(select 1 from pg_constraint where conrelid = 'public.meta_product_feeds'::regclass and conname = 'meta_product_feeds_catalog_owner_fk' and contype = 'f'), 'feed owner must match its catalog owner');
select ok(exists(select 1 from pg_indexes where schemaname = 'public' and indexname = 'meta_api_logs_owner_created_idx'), 'API logs have an owner and time index');

select * from finish();
rollback;
