# GeoPop Data

Pre-built GeoPop dataset for the [GeoPop API](https://github.com/theetaz/geopop). Contains ~175M population grid cells, 258 countries, and ~5.2M GeoNames places.

## Quick start

```bash
export DATABASE_URL="postgres://user:pass@host:5432/geopop"
./ingest.sh
```

Requires: `psql`, `pg_restore`, `curl`.

## Prerequisites

- PostgreSQL with PostGIS extension
- Schema applied (ingest.sh runs init.sql first)

## Data source

- **WorldPop** R2024B 2025 unconstrained 1km
- **Natural Earth** 10m admin 0 countries
- **GeoNames** allCountries (populated places)
