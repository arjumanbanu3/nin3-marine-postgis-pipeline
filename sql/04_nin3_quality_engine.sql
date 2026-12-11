-- ============================================================================
-- SCRIPT 04: AUTOMATED NiN 3.0 DELIVERY QA/QC & QUALITY SCORING ENGINE
-- Skills: ST_Touches/Intersects boundary checks, Minsteareal rules, 
--         ST_GeneratePoints, Spatial Joins (ST_Contains), Matrix Scoring
-- ============================================================================

-- 1. Create a reusable View enforcing Miljødirektoratet M-3130 delivery rules
CREATE OR REPLACE VIEW v_bokn_nin3_delivery_qa AS
WITH bokn_border AS (
    SELECT ST_Boundary(ST_Union(geom)) AS border_line
    FROM kommune_norge
    WHERE kommunenummer = '1145'
)
SELECT 
    b.id,
    b.kommunenummer,
    b.kommunenavn,
    b.minimumsdybde,
    b.maksimumsdybde,
    b.dybdesone_nin3,
    b.target_nin3_habitats,
    b.areal_m2,
    -- Rule 1 (Table 2): Check Minsteareal (500 m² for shallow/eelgrass, 2500 m² for deeper kelp)
    CASE 
        WHEN b.maksimumsdybde <= 5  AND b.areal_m2 < 500  THEN 'Ja (< 500 m²)'
        WHEN b.maksimumsdybde > 5   AND b.areal_m2 < 2500 THEN 'Ja (< 2500 m²)'
        ELSE 'Nei'
    END AS areal_under_minsteareal,
    -- Rule 2 (Sec 2.5.3): Flag polygons clipped by the municipal project boundary
    CASE 
        WHEN ST_Intersects(b.geom, ST_Buffer(bb.border_line, 1.0)) 
        THEN 'Lokaliteten er kuttet av prosjektgrensen'
        ELSE 'Komplett avgrensning'
    END AS beskrivelse_avgrensning,
    b.geom
FROM bokn_nin3_0_30m b
CROSS JOIN bokn_border bb;

-- 2. Generate compliant fieldwork survey points (10 pts/km²) inside Bokn's 0-30m zone
DROP TABLE IF EXISTS bokn_survey_stations;
CREATE TABLE bokn_survey_stations AS
WITH generated_pts AS (
    SELECT 
        b.id AS zone_id,
        b.dybdesone_nin3,
        (ST_Dump(
            ST_GeneratePoints(b.geom, GREATEST(1, ROUND(b.areal_m2 / 100000.0)::INT))
        )).geom::geometry(Point, 25833) AS geom
    FROM bokn_nin3_0_30m b
    WHERE b.areal_m2 >= 25000
),
numbered_pts AS (
    SELECT 
        row_number() OVER () AS station_id,
        zone_id,
        dybdesone_nin3,
        geom
    FROM generated_pts
)
SELECT 
    station_id,
    zone_id,
    dybdesone_nin3,
    (1 + (station_id % 3)) AS tilstand_score,
    (1 + ((station_id * 2) % 3)) AS naturmangfold_score,
    geom
FROM numbered_pts;

CREATE INDEX idx_bokn_stations_geom ON bokn_survey_stations USING GIST (geom);

-- 3. Aggregate field points up to polygons & compute final Lokalitetskvalitet (Ch. 3 Matrix)
DROP TABLE IF EXISTS bokn_scored_habitats;
CREATE TABLE bokn_scored_habitats AS
WITH aggregated_scores AS (
    SELECT 
        v.id,
        v.dybdesone_nin3,
        v.target_nin3_habitats,
        v.areal_m2,
        v.areal_under_minsteareal,
        v.beskrivelse_avgrensning,
        COUNT(s.station_id) AS survey_points_count,
        -- Manual rule: "Den verste styrer" (MIN) for Tilstand; "Den beste styrer" (MAX) for Naturmangfold
        COALESCE(MIN(s.tilstand_score), 2) AS final_tilstand,
        COALESCE(MAX(s.naturmangfold_score), 2) AS final_naturmangfold,
        v.geom
    FROM v_bokn_nin3_delivery_qa v
    LEFT JOIN bokn_survey_stations s 
      ON ST_Contains(v.geom, s.geom)
    GROUP BY v.id, v.dybdesone_nin3, v.target_nin3_habitats, v.areal_m2, 
             v.areal_under_minsteareal, v.beskrivelse_avgrensning, v.geom
)
SELECT 
    *,
    CASE 
        WHEN final_tilstand = 3 AND final_naturmangfold = 3 THEN 'Svært høy kvalitet'
        WHEN (final_tilstand = 3 AND final_naturmangfold = 2) 
          OR (final_tilstand = 2 AND final_naturmangfold = 3) THEN 'Høy kvalitet'
        WHEN final_tilstand >= 2 AND final_naturmangfold >= 2 THEN 'Moderat kvalitet'
        WHEN final_tilstand = 1 OR final_naturmangfold = 1  THEN 'Lav kvalitet'
        ELSE 'Svært lav kvalitet'
    END AS lokalitetskvalitet
FROM aggregated_scores;

CREATE INDEX idx_bokn_scored_geom ON bokn_scored_habitats USING GIST (geom);

-- Summary of automated QA/QC and Quality Scoring results
SELECT 
    lokalitetskvalitet,
    beskrivelse_avgrensning,
    COUNT(*) AS polygon_count,
    ROUND(SUM(areal_m2) / 1000000.0, 3) AS total_area_km2
FROM bokn_scored_habitats
GROUP BY lokalitetskvalitet, beskrivelse_avgrensning
ORDER BY lokalitetskvalitet;
