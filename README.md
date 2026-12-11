Automated NiN 3.0 Marine Habitat ETL & Quality Scoring Engine (PostGIS / SQL)

An end-to-end PostgreSQL / PostGIS spatial data engineering pipeline built to automate pre-fieldwork suitability stratification, regional benchmarking, and regulatory QA/QC for marine ecosystem mapping in Norway (Miljødirektoratet Veileder M-3130 | NiN 3.0).

Business Problem & Domain Context

Before deploying ROVs, drop cameras, or drones to map prioritized NiN 3.0 marine habitats (Ålegrasbunn, Sukkertareskog, Stortareskog), marine ecologists must isolate coastal zones shallower than 30 meters (< 30 m), standardize deliverables to EUREF89 UTM 33N (EPSG:25833), enforce minimum mapping areas (Minsteareal), and generate fieldwork grids at 10 sampling stations per km².
Instead of slow manual desktop GIS workflows, this repository implements the entire spatial ETL and regulatory compliance engine directly inside PostGIS.

Technical Architecture & SQL Skills Demonstrated


Script	Core SQL & PostGIS Capabilities	Functional Purpose
01_schema_and_indexes.sql
	GIST Spatial Indexes, B-Tree Indexes, Find_SRID(), ANALYZE	Indexes 633,786 nationwide bathymetry polygons and 357 Norwegian municipalities for sub-second spatial filtering.
02_nin3_clip_function.sql
	Parameterized PL/pgSQL Functions, CTEs, ST_Transform, ST_MakeValid, ST_Intersection, ST_CollectionExtract	Reprojects only the target municipality to preserve GIST index usage, repairs raw Geonorge self-intersections, clips 0–30 m depth zones in 1.25s, and maps depth strata to NiN 3.0 habitats.
03_rogaland_benchmark.sql
	Multi-table Spatial Joins, Window Functions (RANK() OVER, SUM() OVER)	Ranks all 20 coastal municipalities in Rogaland by 0–30 m mapping area and calculates minimum fieldwork station counts (10 pts/km²).
04_nin3_quality_engine.sql
	Spatial Views, ST_Boundary, ST_GeneratePoints, ST_Contains, Relational Matrix Logic	Enforces Minsteareal thresholds (500 m² / 2500 m²), flags boundary-clipped polygons, and aggregates point-level Tilstand (MIN) and Naturmangfold (MAX) scores into final Lokalitetskvalitet.


Key Analytical Results (Bokn Kommune & Rogaland County)


1. Bokn Kommune (1145) Depth Stratification (0–30 m)

• Execution Performance: Full nationwide filter, clip, reprojection, and stratification completed in 1.25 seconds (667 coastal polygons, 16.05 km²).
• Grunn sublitoral (0.5 – 5 m): 286 polygons | 1.861 km² (Target: NT-10 Ålegrasbunn, NT-02 Blåskjellbunn)
• Mellomdyp sublitoral (5 – 15 m): 247 polygons | 5.889 km² (Target: NT-06 Sublitoral grunn sandbunn, NT-14 Sukkertareskog)
• Dyp sublitoral (15 – 30 m): 134 polygons | 8.299 km² (Target: NT-16 Stortareskog, NT-21 Ruglbunn)
• (Note: Geonorge Dybdeareal starts at 0.5 m below chart datum; intertidal 0–0.5 m zones reside in the separate Tørrfall dataset.)


<img width="1979" height="1398" alt="image" src="https://github.com/user-attachments/assets/fb69d08b-1292-4c9a-92ae-f81aad2c2768" />

2. Rogaland County Regional Benchmark (Top 5 + Bokn)


Rank	Kommune	Shallow Area (0–30 m)	Share of Rogaland	Min. Survey Points (10/km²)
1
	Stavanger (1103)	88.62 km²	16.2%	887
2
	Karmøy (1149)	78.19 km²	14.3%	782
3
	Klepp (1120)	63.21 km²	11.5%	633
4
	Sola (1124)	59.05 km²	10.8%	591
5
	Tysvær (1146)	38.13 km²	7.0%	382
11
	Bokn (1145)	17.05 km²	3.1%	171


3. Automated Regulatory QA/QC Summary (Bokn)

• Boundary-Clipped Polygons Detected: Automatically flagged 16 polygons (2.841 km²) intersecting the municipal border with "Lokaliteten er kuttet av prosjektgrensen".
• Quality Distribution: 41 polygons classified as Høy kvalitet (3.316 km²), 581 as Moderat kvalitet (1.745 km²), and 45 as Lav kvalitet (11.988 km²). (Note: Point-level condition and biodiversity scores are synthetically generated in Script 04 to demonstrate spatial join aggregation and matrix scoring rules.)

Visual Outputs


Clipped 0–30 m NiN 3.0 Depth Zones (Bokn Kommune)


Automated Fieldwork Stations & Quality Scoring (QGIS Zoom-in)


Rogaland County SQL Window-Function Benchmark

<img width="1982" height="1394" alt="image" src="https://github.com/user-attachments/assets/0c4593c7-acf9-45e1-9db4-17cef46973a2" />


Data Sources & Tools

• Data: Kartverket / Geonorge (Dybdeareal_Helelandet, Kommune_Norge)
• Standards: Miljødirektoratet Veileder M-3130 (Kartlegging av marine naturtyper etter NiN 3.0)
• Stack: PostgreSQL 19, PostGIS, pgAdmin 4, QGIS 3
