# Automated NiN 3.0 Marine Habitat ETL & Quality Scoring Engine

**PostgreSQL | PostGIS | Spatial ETL | GIS Automation | Marine Habitat Mapping**

An end-to-end spatial data engineering pipeline built in **PostgreSQL/PostGIS** to automate marine habitat suitability mapping, regional benchmarking, and regulatory quality assessment for **Nature in Norway (NiN 3.0)** ecosystem surveys.

The project replicates a real-world marine GIS workflow used prior to field campaigns involving **ROVs, drop cameras, and drone-based habitat mapping**, transforming raw nationwide bathymetric datasets into decision-ready habitat inventories and QA/QC reports.

---

# Business Problem

Before deploying field-survey equipment, marine ecologists must identify shallow coastal areas suitable for mapping priority NiN 3.0 habitats, including:

- Ålegrasbunn (Seagrass Beds)
- Sukkertareskog (Sugar Kelp Forests)
- Stortareskog (Kelp Forests)

To comply with **Miljødirektoratet Veileder M-3130**, survey areas must:

- Be limited to coastal zones shallower than **30 meters**
- Be standardized to **EUREF89 UTM 33N (EPSG:25833)**
- Satisfy minimum mapping area requirements (*Minsteareal*)
- Generate sufficient sampling locations (**10 survey stations per km²**)
- Pass regulatory QA/QC checks before field deployment

Instead of relying on slow manual desktop GIS workflows, this project automates the entire process directly within **PostGIS**.

---

# Technical Architecture

| Script | SQL / PostGIS Skills Demonstrated | Functional Purpose |
|----------|-----------|--------|
| **01_schema_and_indexes.sql** | GIST Spatial Indexes, B-Tree Indexes, `Find_SRID()`, `ANALYZE` | Optimizes 633,786 nationwide bathymetry polygons and 357 municipalities for high-performance spatial filtering. |
| **02_nin3_clip_function.sql** | PL/pgSQL, CTEs, `ST_Transform`, `ST_MakeValid`, `ST_Intersection`, `ST_CollectionExtract` | Repairs invalid geometries, clips 0–30 m depth zones, and maps depth strata to NiN 3.0 habitat groups. |
| **03_rogaland_benchmark.sql** | Spatial Joins, Window Functions (`RANK() OVER`, `SUM() OVER`) | Ranks municipalities by mapping priority and calculates minimum field-survey requirements. |
| **04_nin3_quality_engine.sql** | Spatial Views, `ST_Boundary`, `ST_GeneratePoints`, `ST_Contains`, Matrix Scoring Logic | Performs automated QA/QC validation and habitat quality scoring. |

---

# Key Analytical Results

## 1. Bokn Municipality (1145) Depth Stratification (0–30 m)

The automated workflow filtered, clipped, reprojected, and stratified nationwide bathymetry data in **1.25 seconds**, producing **667 coastal polygons** representing **16.05 km²** of shallow-water habitat.

**Figure 1. Automated NiN 3.0 Depth Stratification for Bokn Municipality (1145)**

![Figure 1](images/bokn_depth_stratification.png)

### Habitat Distribution

| Depth Zone | Polygons | Area (km²) | Potential Target Habitats |
|------------|-----------|-----------|--------------------------|
| **0.5–5 m (Grunn Sublitoral)** | 286 | 1.861 | NT-10 Ålegrasbunn, NT-02 Blåskjellbunn |
| **5–15 m (Mellomdyp Sublitoral)** | 247 | 5.889 | NT-06 Sublitoral grunn sandbunn, NT-14 Sukkertareskog |
| **15–30 m (Dyp Sublitoral)** | 134 | 8.299 | NT-16 Stortareskog, NT-21 Ruglbunn |

> **Note:** Kartverket's *Dybdeareal* dataset begins at 0.5 m below chart datum. Intertidal areas (0–0.5 m) are maintained in the separate *Tørrfall* dataset.

---

## 2. Rogaland Regional Benchmark

All coastal municipalities in Rogaland were ranked according to their mapped shallow-water area (0–30 m) and corresponding survey requirements.

| Rank | Municipality | Shallow Area (km²) | Share of Rogaland | Minimum Survey Points (10/km²) |
|--------|-------------|-------------------|------------------|-------------------------------|
| 1 | Stavanger (1103) | 88.62 | 16.2% | 887 |
| 2 | Karmøy (1149) | 78.19 | 14.3% | 782 |
| 3 | Klepp (1120) | 63.21 | 11.5% | 633 |
| 4 | Sola (1124) | 59.05 | 10.8% | 591 |
| 5 | Tysvær (1146) | 38.13 | 7.0% | 382 |
| 11 | **Bokn (1145)** | **17.05** | **3.1%** | **171** |

---

## 3. Automated Regulatory QA/QC Summary

The QA/QC engine applies NiN 3.0 mapping rules directly within PostGIS, eliminating manual quality-control workflows.

**Figure 2. Automated NiN 3.0 Regulatory QA/QC and Habitat Quality Assessment**

![Figure 2](images/quality_engine_results.png)

### Boundary Validation

- Automatically detected **16 boundary-clipped polygons**
- Total affected area: **2.841 km²**
- Flagged with the regulatory warning:

```text
Lokaliteten er kuttet av prosjektgrensen
```

### Habitat Quality Classification

| Quality Class | Polygons | Area (km²) |
|--------------|-----------|-----------|
| Høy kvalitet | 41 | 3.316 |
| Moderat kvalitet | 581 | 1.745 |
| Lav kvalitet | 45 | 11.988 |

The quality engine automatically:

- Validates *Minsteareal* thresholds (500 m² and 2500 m²)
- Detects polygons clipped by project boundaries
- Generates survey points using `ST_GeneratePoints()`
- Aggregates biodiversity (*Naturmangfold*) and condition (*Tilstand*) scores
- Computes final *Lokalitetskvalitet* classifications using matrix-based scoring logic

> **Note:** Point-level biodiversity and condition scores are synthetically generated in Script 04 for demonstration purposes.

---

# Performance Highlights

- **633,786** nationwide bathymetry polygons processed
- **357** municipalities indexed
- **1.25-second** clipping and habitat stratification runtime
- Automated geometry validation and repair
- High-performance spatial filtering using **GIST indexes**
- Fully automated habitat classification, benchmarking, and QA/QC

---

# Data Sources

- **Kartverket / Geonorge**
  - Dybdeareal_Helelandet
  - Kommune_Norge

- **Miljødirektoratet**
  - Veileder M-3130: *Kartlegging av marine naturtyper etter NiN 3.0*

---

# Technology Stack

- PostgreSQL




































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


Key Analytical Results & Visual Outputs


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

<img width="1982" height="1394" alt="image" src="https://github.com/user-attachments/assets/0c4593c7-acf9-45e1-9db4-17cef46973a2" />


 
Data Sources & Tools
• Data: Kartverket / Geonorge (Dybdeareal_Helelandet, Kommune_Norge)
• Standards: Miljødirektoratet Veileder M-3130 (Kartlegging av marine naturtyper etter NiN 3.0)
• Stack: PostgreSQL 19, PostGIS, pgAdmin 4, QGIS 3








