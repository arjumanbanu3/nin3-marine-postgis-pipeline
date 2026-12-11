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


<img width="1979" height="1398" alt="image" src="https://github.com/user-attachments/assets/fb69d08b-1292-4c9a-92ae-f81aad2c2768" />

**Figure 1. Automated NiN 3.0 Depth Stratification for Bokn Municipality (1145)**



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


<img width="1982" height="1394" alt="image" src="https://github.com/user-attachments/assets/0c4593c7-acf9-45e1-9db4-17cef46973a2" />

**Figure 2. Automated NiN 3.0 Regulatory QA/QC and Habitat Quality Assessment**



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
- PostGIS
- PL/pgSQL
- pgAdmin 4
- QGIS 3

---

# Skills Demonstrated

### Spatial Database Engineering
- PostgreSQL database design
- PostGIS spatial data modeling
- Spatial indexing using GIST and B-Tree indexes
- Query optimization and execution analysis

### Advanced SQL & PL/pgSQL
- Stored procedures and reusable spatial functions
- Common Table Expressions (CTEs)
- Window functions (`RANK()`, `SUM() OVER`)
- Spatial views and aggregation workflows

### Spatial Analytics & GIS
- Coordinate Reference System (CRS) transformations
- Geometry validation and repair
- Spatial intersection and clipping
- Area-based habitat analysis
- Spatial benchmarking and ranking

### Geospatial ETL Development
- Automated extraction, transformation, and loading (ETL)
- Data standardization to EPSG:25833
- Large-scale spatial data processing
- Automated habitat stratification workflows

### Regulatory QA/QC Automation
- Minimum mapping area (Minsteareal) validation
- Boundary-clipping detection
- Habitat quality scoring
- Rule-based environmental compliance checks

### Environmental & Marine GIS Analytics
- NiN 3.0 habitat mapping
- Marine ecosystem suitability assessment
- Survey planning and sampling design
- Biodiversity and condition score aggregation

---

# Performance Highlights

- Processed **633,786** nationwide bathymetry polygons
- Indexed **357** Norwegian municipalities
- Completed municipality-level clipping and habitat stratification in **1.25 seconds**
- Generated **667** habitat polygons covering **16.05 km²** in Bokn Municipality
- Automated geometry validation and repair of raw Geonorge datasets
- Enabled sub-second spatial filtering through optimized GIST indexes
- Automated habitat classification, regional benchmarking, and QA/QC workflows entirely within PostGIS

---

# Data Sources

### Kartverket / Geonorge

- `Dybdeareal_Helelandet`
- `Kommune_Norge`

### Regulatory Framework

**Miljødirektoratet Veileder M-3130**
*Kartlegging av marine naturtyper etter NiN 3.0*

---

# Repository Structure

```text
├── 01_schema_and_indexes.sql
├── 02_nin3_clip_function.sql
├── 03_rogaland_benchmark.sql
├── 04_nin3_quality_engine.sql
├── images/
│   ├── bokn_depth_stratification.png
│   └── quality_engine_results.png
└── README.md
```

---

# Future Enhancements

- Integration with ROV and field-survey observations
- Automated generation of survey grids and waypoint exports
- County-wide habitat suitability dashboards
- Power BI integration for monitoring habitat inventory statistics
- Support for additional NiN 3.0 marine ecosystem categories

---

# Author

Developed as a spatial data engineering and GIS automation project demonstrating the use of **PostgreSQL**, **PostGIS**, **advanced SQL**, and **environmental analytics** to solve real-world marine habitat mapping and regulatory compliance challenges.



