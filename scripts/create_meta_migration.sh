#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

SCHEMA_FILE="supabase/schemas/meta_catalog_core.sql"
if [[ ! -f "$SCHEMA_FILE" ]]; then
  echo "Missing canonical schema: $SCHEMA_FILE" >&2
  exit 1
fi

supabase migration new meta_catalog_core
MIGRATION_FILE="$(find supabase/migrations -maxdepth 1 -type f -name '*_meta_catalog_core.sql' -print | sort | tail -n 1)"

if [[ -z "$MIGRATION_FILE" || ! -f "$MIGRATION_FILE" ]]; then
  echo "Supabase CLI did not create the expected migration file." >&2
  exit 1
fi

cp "$SCHEMA_FILE" "$MIGRATION_FILE"
echo "Generated migration: $MIGRATION_FILE"
