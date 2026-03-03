-- GeoPop schema: WorldPop population grid + GeoNames places + Natural Earth countries
CREATE EXTENSION IF NOT EXISTS postgis;

-- ── WorldPop 1km population grid ──
CREATE TABLE IF NOT EXISTS population (
    cell_id INTEGER PRIMARY KEY,
    pop     REAL    NOT NULL
);

CREATE OR REPLACE FUNCTION get_population(lat DOUBLE PRECISION, lon DOUBLE PRECISION)
RETURNS REAL AS $$
DECLARE
    cid INTEGER;
    result REAL;
BEGIN
    cid := (FLOOR((90.0 - lat) * 120.0))::INTEGER * 43200
         + (FLOOR((lon + 180.0) * 120.0))::INTEGER;
    SELECT pop INTO result FROM population WHERE cell_id = cid;
    RETURN COALESCE(result, 0.0);
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ── Natural Earth 10m country boundaries ──
CREATE TABLE IF NOT EXISTS countries (
    gid         SERIAL PRIMARY KEY,
    iso_a2      CHAR(2),
    iso_a3      CHAR(3),
    name        TEXT NOT NULL,
    formal_name TEXT,
    continent   TEXT NOT NULL,
    region_un   TEXT,
    subregion   TEXT,
    type        TEXT,
    sovereign   BOOLEAN NOT NULL DEFAULT true,
    pop_est     BIGINT,
    geom        GEOMETRY(MultiPolygon, 4326) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_countries_geom ON countries USING GiST (geom);
CREATE INDEX IF NOT EXISTS idx_countries_iso_a2 ON countries (iso_a2);
CREATE INDEX IF NOT EXISTS idx_countries_iso_a3 ON countries (iso_a3);
CREATE INDEX IF NOT EXISTS idx_countries_continent ON countries (LOWER(continent));
CREATE INDEX IF NOT EXISTS idx_countries_region_un ON countries (LOWER(region_un));

-- ── GeoNames reverse geocoding ──
CREATE TABLE IF NOT EXISTS admin1_codes (
    code TEXT PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS admin2_codes (
    code TEXT PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS geonames (
    geonameid    INTEGER PRIMARY KEY,
    name         TEXT NOT NULL,
    latitude     DOUBLE PRECISION NOT NULL,
    longitude    DOUBLE PRECISION NOT NULL,
    feature_code TEXT,
    country_code CHAR(2),
    admin1_code  TEXT,
    admin2_code  TEXT,
    population   BIGINT,
    geom         GEOMETRY(Point, 4326) NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_geonames_geom ON geonames USING GiST (geom);
CREATE INDEX IF NOT EXISTS idx_geonames_geog ON geonames USING GiST ((geom::geography));
