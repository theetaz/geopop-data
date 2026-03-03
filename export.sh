#!/usr/bin/env bash
# Export GeoPop data from PostgreSQL for use with ingest.sh
set -euo pipefail

DATABASE_URL="${DATABASE_URL:?Set DATABASE_URL}"
OUTPUT="${1:-geopop_data.dump}"

echo "==> Exporting GeoPop data..."
pg_dump "$DATABASE_URL" \
  --data-only \
  --format=custom \
  -t population -t countries -t geonames -t admin1_codes -t admin2_codes \
  -f "$OUTPUT"

echo "==> Created $OUTPUT ($(du -h "$OUTPUT" | cut -f1))"
echo "    Upload to GitHub Release: gh release upload <tag> $OUTPUT"
