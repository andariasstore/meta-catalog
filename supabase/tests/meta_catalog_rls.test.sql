begin;

select plan(35);

select has_table('public', 'meta_business_assets', 'business assets table exists');
select has_table('public', 'meta_catalogs', 'catalogs table exists');
select has_table('public', 'meta_product_items', 'product items table exists');
select has_table('public', 'meta_product_feeds', 'product feeds table exists');
select has_table('public', 'meta_api_logs', 'API logs table exists');

select ok((select c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relname = 'meta_business_assets'), 'business assets has RLS enabled');
select ok((select c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relname = 'meta_catalogs'), 'catalogs has RLS enabled');
select ok((select c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relname = 'meta_product_items'), 'product items has RLS enabled');
select ok((select c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relname = 'meta_product_feeds'), 'product feeds has RLS enabled');
select ok((select c.relrowsecurity from pg_class c join pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relname = 'meta_api_logs'), 'API logs has RLS enabled');

select ok(not has_table_privilege('anon', 'public.meta_business_assets', 'SELECT'), 'anon cannot read business assets');
select ok(not has_table_privilege('anon', 'public.meta_catalogs', 'SELECT'), 'anon cannot read catalogs');
select ok(not has_table_privilege('anon', 'public.meta_product_items', 'SELECT'), 'anon cannot read product items');
select ok(not has_table_privilege('anon', 'public.meta_product_feeds', 'SELECT'), 'anon cannot read product feeds');
select ok(not has_table_privilege('anon', 'public.meta_api_logs', 'SELECT'), 'anon cannot read API logs');

select ok(not has_table_privilege('authenticated', 'public.meta_business_assets', 'INSERT'), 'authenticated cannot insert business assets directly');
select ok(not has_table_privilege('authenticated', 'public.meta_business_assets', 'UPDATE'), 'authenticated cannot update business assets directly');
select ok(not has_table_privilege('authenticated', 'public.meta_business_assets', 'DELETE'), 'authenticated cannot delete business assets directly');
select ok(not has_table_privilege('authenticated', 'public.meta_catalogs', 'INSERT'), 'authenticated cannot insert catalogs directly');
select ok(not has_table_privilege('authenticated', 'public.meta_catalogs', 'UPDATE'), 'authenticated cannot update catalogs directly');
select ok(not has_table_privilege('authenticated', 'public.meta_catalogs', 'DELETE'), 'authenticated cannot delete catalogs directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_items', 'INSERT'), 'authenticated cannot insert product items directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_items', 'UPDATE'), 'authenticated cannot update product items directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_items', 'DELETE'), 'authenticated cannot delete product items directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_feeds', 'INSERT'), 'authenticated cannot insert feeds directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_feeds', 'UPDATE'), 'authenticated cannot update feeds directly');
select ok(not has_table_privilege('authenticated', 'public.meta_product_feeds', 'DELETE'), 'authenticated cannot delete feeds directly');
select ok(not has_table_privilege('authenticated', 'public.meta_api_logs', 'INSERT'), 'authenticated cannot insert API logs directly');
select ok(not has_table_privilege('authenticated', 'public.meta_api_logs', 'UPDATE'), 'authenticated cannot update API logs directly');
select ok(not has_table_privilege('authenticated', 'public.meta_api_logs', 'DELETE'), 'authenticated cannot delete API logs directly');

select ok(exists(select 1 from pg_policies where schemaname = 'public' and tablename = 'meta_business_assets' and policyname = 'meta_business_assets_admin_select' and cmd = 'SELECT' and qual like '%meta_admin%' and qual like '%auth.uid%'), 'business assets select policy checks admin claim and owner');
select ok(exists(select 1 from pg_policies where schemaname = 'public' and tablename = 'meta_catalogs' and policyname = 'meta_catalogs_admin_select' and cmd = 'SELECT' and qual like '%meta_admin%' and qual like '%auth.uid%'), 'catalogs select policy checks admin claim and owner');
select ok(exists(select 1 from pg_policies where schemaname = 'public' and tablename = 'meta_product_items' and policyname = 'meta_product_items_admin_select' and cmd = 'SELECT' and qual like '%meta_admin%' and qual like '%auth.uid%'), 'product items select policy checks admin claim and owner');
select ok(exists(select 1 from pg_policies where schemaname = 'public' and tablename = 'meta_product_feeds' and policyname = 'meta_product_feeds_admin_select' and cmd = 'SELECT' and qual like '%meta_admin%' and qual like '%auth.uid%'), 'product feeds select policy checks admin claim and owner');
select ok(exists(select 1 from pg_policies where schemaname = 'public' and tablename = 'meta_api_logs' and policyname = 'meta_api_logs_admin_select' and cmd = 'SELECT' and qual like '%meta_admin%' and qual like '%auth.uid%'), 'API logs select policy checks admin claim and owner');

select * from finish();
rollback;
