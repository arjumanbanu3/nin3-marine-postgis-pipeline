-- ============================================================================
-- SCRIPT 03: REGIONAL ROGALAND BENCHMARKING & FIELDWORK EFFORT MODELING
-- Skills: Spatial Joins, CTEs, Window Functions (RANK, SUM OVER), Domain Math
-- ============================================================================

WITH rogaland_coastal AS (
    SELECT 
        k.kommunenummer,
        k.kommunenavn,
        COUNT(d.objectid) AS depth_polygon_count,
        ROUND(
            SUM(ST_Area(ST_Intersection(ST_MakeValid(d.geom), ST_MakeValid(k.geom))))::NUMERIC / 1000000.0, 
            2
        ) AS shallow_area_0_30m_km2
    FROM kommune_norge k
    JOIN dybdeareal_helelandet d 
      ON ST_Intersects(d.geom, k.geom)
    WHERE k.kommunenummer LIKE '11%' -- Rogaland county code
      AND d.maksimumsdybde <= 30
      AND d.minimumsdybde >= -5
    GROUP BY k.kommunenummer, k.kommunenavn
)
SELECT 
    RANK() OVER (ORDER BY shallow_area_0_30m_km2 DESC) AS rogaland_rank,
    kommunenummer,
    kommunenavn,
    depth_polygon_count,
    shallow_area_0_30m_km2,
    ROUND(
        (shallow_area_0_30m_km2 / SUM(shallow_area_0_30m_km2) OVER ()) * 100, 
        1
    ) AS pct_of_rogaland_total,
    -- Miljødirektoratet M-3130 Sec 2.2.2: Minimum 10 sampling points per km²
    CEIL(shallow_area_0_30m_km2 * 10) AS min_required_survey_points
FROM rogaland_coastal
WHERE shallow_area_0_30m_km2 > 0
ORDER BY rogaland_rank;
