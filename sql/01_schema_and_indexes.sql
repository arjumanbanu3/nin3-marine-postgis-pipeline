-- ============================================================================
-- SCRIPT 01: SCHEMA VERIFICATION & SPATIAL INDEXING
-- Project: NiN 3.0 Marine Habitat Mapping Pipeline (Miljødirektoratet M-3130)
-- ============================================================================

-- 1. Clean up initial sandbox tables (optional)
DROP TABLE IF EXISTS bokn_boundary CASCADE;
DROP TABLE IF EXISTS bokn_buffer_500m CASCADE;

-- 2. Verify row counts and Coordinate Reference Systems (SRID)
SELECT 
    'kommune_norge' AS table_name,
    COUNT(*) AS row_count,
    Find_SRID('public', 'kommune_norge', 'geom') AS srid
FROM kommune_norge
UNION ALL
SELECT 
    'dybdeareal_helelandet' AS table_name,
    COUNT(*) AS row_count,
    Find_SRID('public', 'dybdeareal_helelandet', 'geom') AS srid
FROM dybdeareal_helelandet;

-- 3. Ensure GIST spatial indexes and B-Tree attribute indexes exist
CREATE INDEX IF NOT EXISTS idx_kommune_norge_geom ON kommune_norge USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_kommune_norge_nr   ON kommune_norge (kommunenummer);
CREATE INDEX IF NOT EXISTS idx_dybde_norge_geom   ON dybdeareal_helelandet USING GIST (geom);
CREATE INDEX IF NOT EXISTS idx_dybde_maks_depth   ON dybdeareal_helelandet (maksimumsdybde);

-- 4. Update query planner statistics for optimal spatial join performance
ANALYZE kommune_norge;
ANALYZE dybdeareal_helelandet;
