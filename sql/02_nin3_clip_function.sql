-- ============================================================================
-- SCRIPT 02: PARAMETERIZED SPATIAL CLIPPING & NiN 3.0 DEPTH STRATIFICATION
-- Description: Extracts 0-30m coastal zones in EPSG:25833 using index-assisted
--              CRS transformation to avoid full-table reprojection overhead.
-- ============================================================================

CREATE OR REPLACE FUNCTION get_nin3_depth_zones(
    p_kommunenummer TEXT,
    p_max_depth NUMERIC DEFAULT 30
)
RETURNS TABLE (
    id BIGINT,
    kommunenummer TEXT,
    kommunenavn TEXT,
    minimumsdybde NUMERIC,
    maksimumsdybde NUMERIC,
    dybdesone_nin3 TEXT,
    target_nin3_habitats TEXT,
    areal_m2 NUMERIC,
    geom geometry(MultiPolygon, 25833)
) AS $$
DECLARE
    v_dybde_srid INT;
BEGIN
    SELECT Find_SRID('public', 'dybdeareal_helelandet', 'geom') INTO v_dybde_srid;

    RETURN QUERY
    WITH target_kommune AS (
        SELECT 
            k.kommunenummer::TEXT,
            k.kommunenavn::TEXT,
            ST_Transform(ST_MakeValid(k.geom), v_dybde_srid) AS geom_native
        FROM kommune_norge k
        WHERE k.kommunenummer::TEXT = p_kommunenummer
    ),
    clipped AS (
        SELECT 
            tk.kommunenummer,
            tk.kommunenavn,
            d.minimumsdybde::NUMERIC,
            d.maksimumsdybde::NUMERIC,
            ST_Transform(
                ST_CollectionExtract(
                    ST_Intersection(ST_MakeValid(d.geom), tk.geom_native), 
                    3
                ), 
                25833
            ) AS geom_25833
        FROM dybdeareal_helelandet d
        JOIN target_kommune tk 
          ON ST_Intersects(d.geom, tk.geom_native)
        WHERE d.maksimumsdybde <= p_max_depth
          AND d.minimumsdybde >= -5
    )
    SELECT 
        row_number() OVER () AS id,
        c.kommunenummer,
        c.kommunenavn,
        c.minimumsdybde,
        c.maksimumsdybde,
        CASE 
            WHEN c.maksimumsdybde <= 0.5 THEN '1. Tørrfallssone (0 - 0.5m)'
            WHEN c.maksimumsdybde <= 5   THEN '2. Grunn sublitoral (0.5 - 5m)'
            WHEN c.maksimumsdybde <= 15  THEN '3. Mellomdyp sublitoral (5 - 15m)'
            ELSE '4. Dyp sublitoral (15 - 30m)'
        END AS dybdesone_nin3,
        CASE 
            WHEN c.maksimumsdybde <= 0.5 THEN 'NT-03 Tangsamfunn, NT-05 Tidevannsmudderflate, NT-01 Litoralbasseng'
            WHEN c.maksimumsdybde <= 5   THEN 'NT-10 Ålegrasbunn, NT-11 Dvergålegrasbunn, NT-02 Blåskjellbunn'
            WHEN c.maksimumsdybde <= 15  THEN 'NT-06 Sublitoral grunn sandbunn, NT-14 Sukkertareskog'
            ELSE 'NT-16 Stortareskog, NT-21 Ruglbunn, NT-08 O-skjellbunn'
        END AS target_nin3_habitats,
        ROUND(ST_Area(c.geom_25833)::NUMERIC, 2) AS areal_m2,
        ST_Multi(c.geom_25833)::geometry(MultiPolygon, 25833) AS geom
    FROM clipped c
    WHERE NOT ST_IsEmpty(c.geom_25833);
END;
$$ LANGUAGE plpgsql;

-- Materialize output table for Bokn Kommune ('1145')
DROP TABLE IF EXISTS bokn_nin3_0_30m;
CREATE TABLE bokn_nin3_0_30m AS
SELECT * FROM get_nin3_depth_zones('1145', 30);

CREATE INDEX idx_bokn_nin3_geom ON bokn_nin3_0_30m USING GIST (geom);

-- Summary check of clipped Bokn zones
SELECT 
    dybdesone_nin3,
    COUNT(*) AS polygon_count,
    ROUND(SUM(areal_m2) / 1000000.0, 3) AS total_area_km2
FROM bokn_nin3_0_30m
GROUP BY dybdesone_nin3
ORDER BY dybdesone_nin3;
