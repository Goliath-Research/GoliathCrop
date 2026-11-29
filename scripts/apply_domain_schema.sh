#!/usr/bin/env bash
# Apply GoliathCrop domain PostgreSQL DDL (Phase 1 core schemas).
#
# Run after GoliathApp platform schema is present on the database.
#
# Example:
#   export PGHOST=localhost PGPORT=5432 PGDATABASE=goliath_crop PGUSER=postgres
#   export PGPASSWORD='...'
#   ./scripts/apply_domain_schema.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SCHEMA_DIR="$REPO_ROOT/database/schema"

: "${PGHOST:?Set PGHOST (libpq host)}"
export PGPORT="${PGPORT:-5432}"
: "${PGDATABASE:?Set PGDATABASE (libpq database name)}"
: "${PGUSER:?Set PGUSER (libpq user)}"
# Use PGSSLMODE=verify-full with PGSSLROOTCERT for verified TLS (required in CI and production).

if [[ -z "${PGPASSWORD:-}" && -z "${PGPASSFILE:-}" ]]; then
  echo "Set PGPASSWORD or PGPASSFILE for database authentication." >&2
  exit 1
fi

if ! command -v psql >/dev/null 2>&1; then
  echo "psql is not on PATH; install postgresql-client." >&2
  exit 1
fi

SCRIPTS=(
  00_extensions.sql
  portal_semantic_row_types.sql
  01_crop_core.sql
  02_crop_ops.sql
  03_crop_trial.sql
  04_rbac_crop.sql
  05_nav_crop.sql
  06_crop_obs.sql
  07_crop_semantic_mvp.sql
  08_crop_wf_wake.sql
  09_crop_obs_sensors.sql
  10_crop_img.sql
  11_crop_alerts.sql
  12_crop_scout.sql
  13_crop_irrigation.sql
  14_crop_yield.sql
  15_crop_lab_integrations.sql
)

for name in "${SCRIPTS[@]}"; do
  path="$SCHEMA_DIR/$name"
  if [[ ! -f "$path" ]]; then
    echo "missing domain schema file: $path" >&2
    exit 1
  fi
done

echo "[INFO] GoliathCrop domain schema: database=${PGDATABASE} host=${PGHOST}"
psql -X -q -v ON_ERROR_STOP=1 -c "SELECT current_user AS db_user, version();"

for name in "${SCRIPTS[@]}"; do
  echo "[INFO] applying database/schema/${name}"
  psql -X -q -v ON_ERROR_STOP=1 -f "$SCHEMA_DIR/$name"
done

echo "[INFO] domain schema apply complete (${#SCRIPTS[@]} files)"
