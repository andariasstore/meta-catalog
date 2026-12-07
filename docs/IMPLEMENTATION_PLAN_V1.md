# Implementation Plan V1.0 — Meta Product Catalog

Status: implementation in progress  
Repository: `andariasstore/meta-catalog`  
Working branch: `implementation/v1.0-foundation`  
Architecture: Single Business / Single Admin

## Locked decisions

- Supabase Edge Functions and PostgreSQL are the backend.
- One Meta Business, one System User, one global `META_ACCESS_TOKEN`, and one Supabase administrator.
- The administrator is authenticated through Supabase Auth and authorized using server-managed `app_metadata.meta_admin = true`.
- The Meta access token is stored manually in Supabase Secrets and is never sent to a client.
- All backend resources use the `meta` prefix.
- Meta Graph API version is configured through `META_GRAPH_API_VERSION`; verify that the configured version remains supported before release.
- V1.0 includes Catalog, Product Item, Product Feed read/update/delete and URL/file upload operations.
- Catalog Webhooks and feed creation are excluded from V1.0 and reserved for V1.1.
- No hosted migration, Edge Function deployment, secret write, or merge to `main` is performed by CI.

## Stage 1 — Repository foundation and database/RLS

- [x] Initialize repository README.
- [x] Add Supabase project configuration.
- [x] Add canonical SQL for the five V1.0 tables.
- [x] Add owner-bound foreign keys, uniqueness constraints, and indexes.
- [x] Enable RLS on every public table.
- [x] Grant authenticated users SELECT only; deny anonymous access and direct client writes.
- [x] Restrict SELECT policies to matching owner and server-managed admin claim.
- [x] Add pgTAP RLS and constraint test files.
- [x] Add static repository audit and GitHub Actions CI.
- [ ] Generate and commit the timestamped migration using `supabase migration new`.
- [ ] Run CI and resolve any failures.
- [ ] Audit the final diff and request review before any merge.

## Database model

| Table | Purpose |
|---|---|
| `meta_business_assets` | Single Business mapping; one row per administrator |
| `meta_catalogs` | Meta Catalog mapping |
| `meta_product_items` | Product Item ID and retailer ID mapping |
| `meta_product_feeds` | Product Feed mapping |
| `meta_api_logs` | Minimal API operation audit |

No webhook event table is created in V1.0.

## RLS model

- `anon`: no privileges.
- `authenticated`: SELECT only, subject to RLS.
- SELECT policy requires `owner_user_id = auth.uid()` and `app_metadata.meta_admin = true`.
- No authenticated INSERT, UPDATE, or DELETE grants or policies.
- Edge Functions perform mutations after verifying the caller's JWT and administrator claim.
- Service-role credentials remain server-side.

## Stage 2 — Shared Edge Function foundation

- `meta-client`: versioned Graph API client, timeout, pagination, and error normalization.
- `meta-auth`: Supabase JWT validation and administrator authorization.
- `meta-validation`: request validation and allowlists.
- `meta-response`: consistent success/error envelope and request IDs.
- `meta-errors`: Meta error mapping and redaction.
- `meta-ownership`: owner and local mapping checks.

## Stage 3 — Catalog and Product Item APIs

Implement the approved function set:
- `meta-connection-check`
- `meta-catalog-list`, `meta-catalog-create`, `meta-catalog-get`
- `meta-product-list`, `meta-product-get`, `meta-product-create`, `meta-product-update`, `meta-product-delete`

Product create must explicitly disable accidental upsert. Validate Meta price encoding and supported fields against the official Product Item reference.

## Stage 4 — Product Feed and uploads

Implement:
- `meta-feed-list`, `meta-feed-get`, `meta-feed-update`, `meta-feed-delete`
- `meta-feed-upload-create` for URL source
- `meta-feed-upload-file` for multipart file source
- `meta-feed-upload-list`, `meta-feed-upload-get`

Validate upload format, file size, MIME type, and URL safety. Treat a successful upload request as an accepted upload, not proof of completed processing. Read the upload resource status.

## API response convention

Success:

```json
{
  "success": true,
  "data": {},
  "meta": {
    "request_id": "..."
  }
}
```

Error:

```json
{
  "success": false,
  "error": {
    "code": "...",
    "message": "...",
    "details": {}
  },
  "meta": {
    "request_id": "..."
  }
}
```

Never return Meta tokens, App Secrets, authorization headers, or raw sensitive request payloads.

## Automated validation

GitHub Actions runs:
1. Static repository audit and secret-pattern scan.
2. Supabase CLI migration generation from the canonical schema.
3. Local Supabase startup.
4. Database lint.
5. Supabase security advisors.
6. pgTAP RLS and constraint tests.
7. Generated migration artifact upload.

CI must not link to or mutate a hosted Supabase project. Hosted migration and deployment are separate, explicit operations.

## Out of scope

- Meta webhook subscription and event processing.
- Feed creation endpoint.
- Multiple businesses, users, or per-tenant credentials.
- OAuth onboarding and automated token refresh.
- Commerce API, Instagram API, WhatsApp Business API, and Conversions API.
- Automatic merge to `main` or production deployment.
