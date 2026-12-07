# Meta Product Catalog API

Supabase Edge Functions and PostgreSQL backend for a single Meta Business and a single administrator.

## V1.0 scope

- Repository foundation and automated validation
- PostgreSQL schema and Row Level Security for Business assets, catalogs, products, feeds, and API audit logs
- Meta Catalog, Product Item, Product Feed, and feed upload Edge Functions (subsequent implementation stages)

## Security model

- One administrator authenticated with Supabase Auth and a server-managed `app_metadata.meta_admin` claim.
- Client reads require both the administrator claim and matching `owner_user_id`.
- Authenticated clients have no direct table write privileges.
- Mutations are performed by authenticated Edge Functions; privileged database credentials stay server-side.
- No Meta access token or App Secret is committed to this repository.

## Database development

The canonical SQL is `supabase/schemas/meta_catalog_core.sql`. Generate a timestamped migration with the official Supabase CLI:

```bash
bash scripts/create_meta_migration.sh
```

Then validate locally:

```bash
python scripts/audit_meta_repository.py
supabase start
supabase db lint --fail-on error
supabase db advisors --fail-on error --type all
supabase test db
```

GitHub Actions runs these checks against a local Supabase stack and uploads the generated migration as an artifact. It does not deploy to a hosted Supabase project.

## V1.0 exclusions

Catalog Webhooks, feed creation, multi-tenant credentials, automatic token lifecycle management, deployment, and production secret configuration.
