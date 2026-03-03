#!/usr/bin/env bash
# GeoPop data ingest: pull from GitHub and restore into PostgreSQL
set -euo pipefail

DATABASE_URL="${DATABASE_URL:?Set DATABASE_URL}"
RELEASE_URL="${GEOPOP_DATA_URL:-https://github.com/theetaz/geopop-data/releases/latest/download/geopop_data.dump}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> GeoPop data ingest"
echo "    Database: ${DATABASE_URL%%@*}@${DATABASE_URL#*@}"
echo ""

# 1. Apply schema
echo "==> Applying schema..."
if [[ -f "$SCRIPT_DIR/init.sql" ]]; then
  psql "$DATABASE_URL" -f "$SCRIPT_DIR/init.sql" -v ON_ERROR_STOP=1
else
  echo "    init.sql not found, skipping (tables may already exist)"
fi

# 2. Download and restore data
echo "==> Downloading data (~1.1 GB)..."
TMP_DUMP=$(mktemp)
trap "rm -f $TMP_DUMP" EXIT

if curl -fsSL --progress-bar "$RELEASE_URL" -o "$TMP_DUMP"; then
  echo "==> Restoring data..."
  pg_restore -d "$DATABASE_URL" --data-only --no-owner --no-acl "$TMP_DUMP" || true
  echo "==> Done."
else
  echo "ERROR: Download failed. Check GEOPOP_DATA_URL or network."
  exit 1
fi
