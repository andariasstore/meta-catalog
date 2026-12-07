# Meta Product Catalog API

Supabase Edge Functions and PostgreSQL backend for a single Meta Business and a single administrator.

## V1.0 scope

- Repository foundation and automated validation
- PostgreSQL schema and Row Level Security for Business assets, catalogs, products, feeds, and API audit logs
- Meta Catalog, Product Item, Product Feed, and feed upload Edge Functions (implemented in subsequent stages)

## Security model

- One administrator authenticated with Supabase Auth and a server-managed `app_metadata.meta_admin` claim.
- Client access is read-only and restricted by owner identity and administrator claim.
- Mutations are performed by authenticated Edge Functions; privileged database credentials are never exposed to clients.
- No Meta access token or App Secret is committed to this repository.

## Development

Use Supabase CLI v3. Run `supabase --help` to inspect installed commands, then start the local stack and run database tests. CI validates migration syntax and RLS tests locally. CI does not deploy to a hosted Supabase project.

## Versioning

V1.0 excludes Catalog Webhooks, feed creation, multi-tenant credentials, and automatic token lifecycle management.
