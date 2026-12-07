# Meta Catalog Database and RLS — V1.0

## Scope

The canonical schema is stored in `supabase/schemas/meta_catalog_core.sql`. The migration file must be generated with the Supabase CLI using:

```bash
bash scripts/create_meta_migration.sh
```

This script calls `supabase migration new meta_catalog_core` and copies the canonical SQL into the CLI-generated timestamped migration. Commit the generated migration before applying it to any environment.

## Tables

| Table | Purpose |
|---|---|
| `meta_business_assets` | One Business asset mapping for the single administrator |
| `meta_catalogs` | Meta catalog mappings |
| `meta_product_items` | Product item and retailer ID mappings |
| `meta_product_feeds` | Product feed mappings |
| `meta_api_logs` | Minimal operational audit log |

Catalog webhook events are excluded from V1.0 and reserved for V1.1.

## Single-admin authorization

Every table is owned by `owner_user_id`. Authenticated reads require both:

- `auth.uid() = owner_user_id`
- Server-managed JWT claim `app_metadata.meta_admin = true`

Do not use `user_metadata` / `raw_user_meta_data` for authorization. Set the claim through a trusted administrative process; never let the client update it.

## Database privileges

- `anon`: no table privileges.
- `authenticated`: SELECT only, further restricted by RLS.
- `service_role`: server-side table privileges and RLS bypass.
- No direct authenticated INSERT, UPDATE, or DELETE policies.
- All writes must pass through authenticated Edge Functions with administrator authorization.

## API exposure

New Supabase projects may not expose newly created public tables through the Data API by default. If direct authenticated SELECT is required, explicitly expose the tables in the project's Data API settings. RLS and SQL grants remain required; exposing a table does not replace either control.

## Validation

- `python scripts/audit_meta_repository.py`
- `supabase start`
- `supabase db lint --fail-on error`
- `supabase test db`

CI generates a temporary migration with the official CLI command, applies it to the local Supabase stack, runs pgTAP tests and uploads the generated migration as an artifact. It does not connect to or mutate a hosted project.
