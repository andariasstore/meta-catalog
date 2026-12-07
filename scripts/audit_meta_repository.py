from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
SCHEMA = ROOT / "supabase/schemas/meta_catalog_core.sql"
RLS_TESTS = ROOT / "supabase/tests/meta_catalog_rls.test.sql"
CONSTRAINT_TESTS = ROOT / "supabase/tests/meta_catalog_constraints.test.sql"
CONFIG = ROOT / "supabase/config.toml"

EXPECTED_TABLES = [
    "meta_business_assets",
    "meta_catalogs",
    "meta_product_items",
    "meta_product_feeds",
    "meta_api_logs",
]

errors = []

for path in (SCHEMA, RLS_TESTS, CONSTRAINT_TESTS, CONFIG):
    if not path.is_file():
        errors.append(f"Missing required file: {path.relative_to(ROOT)}")

if SCHEMA.is_file():
    sql = SCHEMA.read_text(encoding="utf-8")
    lowered = sql.lower()

    for table in EXPECTED_TABLES:
        if not re.search(rf"create\\s+table\\s+if\\s+not\\s+exists\\s+public\\.{table}\\b", lowered):
            errors.append(f"Missing table definition: public.{table}")
        if not re.search(rf"alter\\s+table\\s+public\\.{table}\\s+enable\\s+row\\s+level\\s+security", lowered):
            errors.append(f"RLS is not enabled: public.{table}")
        if not re.search(rf"create\\s+policy\\s+{table}_admin_select\\b", lowered):
            errors.append(f"Missing admin SELECT policy: public.{table}")

    if "raw_user_meta_data" in lowered or "user_metadata" in lowered:
        errors.append("Unsafe user-editable metadata is referenced for authorization.")
    if "meta_webhook_events" in lowered:
        errors.append("Webhook event table is out of V1.0 scope.")
    if re.search(r"create\\s+policy[\\s\\S]{0,180}\\bfor\\s+(insert|update|delete|all)\\b", lowered):
        errors.append("Client write policy detected; V1.0 requires server-mediated writes only.")

if RLS_TESTS.is_file():
    tests = RLS_TESTS.read_text(encoding="utf-8").lower()
    for table in EXPECTED_TABLES:
        if table not in tests:
            errors.append(f"RLS test does not reference {table}.")
    if "select plan(35)" not in tests:
        errors.append("RLS pgTAP plan count changed; update the test plan deliberately.")

if CONSTRAINT_TESTS.is_file():
    tests = CONSTRAINT_TESTS.read_text(encoding="utf-8").lower()
    if "select plan(10)" not in tests:
        errors.append("Constraint pgTAP plan count changed; update the test plan deliberately.")
    for constraint in (
        "meta_business_assets_one_per_admin",
        "meta_catalogs_owner_catalog_unique",
        "meta_product_items_catalog_item_unique",
        "meta_product_items_catalog_retailer_unique",
        "meta_product_feeds_catalog_feed_unique",
    ):
        if constraint not in tests:
            errors.append(f"Constraint test missing: {constraint}")

# Detect likely committed Meta long-lived tokens; empty secret placeholders are allowed.
for path in ROOT.rglob("*"):
    if not path.is_file() or ".git" in path.parts:
        continue
    if path.suffix.lower() in {".png", ".jpg", ".jpeg", ".gif", ".pdf"}:
        continue
    try:
        content = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    if re.search(r"\\bEA[A-Za-z0-9]{30,}\\b", content):
        errors.append(f"Possible Meta access token found in {path.relative_to(ROOT)}.")

if errors:
    print("Repository audit FAILED:")
    for error in errors:
        print(f"- {error}")
    sys.exit(1)

print("Repository audit PASSED.")
print(f"Verified {len(EXPECTED_TABLES)} tables, admin RLS policies, constraints, and token scan.")
