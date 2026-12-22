# Global Satellite-Based Fire Alert Verification and Response Management

GMT352 - Geographical Information Systems Final Project

Hacettepe University  
Department of Geomatics Engineering

## 1. Problem Definition

Satellite sensors detect thermal anomalies across large geographical areas. However, multiple detections may represent the same fire event, and some thermal anomalies may originate from industrial activities or other heat sources.

The main problem is identifying potential fire incidents, verifying satellite observations and coordinating available response teams efficiently.

## 2. Project Objectives

- Collect satellite-based fire detections worldwide.
- Group spatially and temporally related detections.
- Identify potential fire incidents.
- Support incident verification.
- Identify the nearest available and suitable response team.
- Monitor assignments and response times.
- Visualize fire incidents and spatial patterns using GIS.

## 3. Study Area

The study covers the world. We will compare satellite detections by country, continent and month, using the same observation period for each comparison.

A fire may extend across a border. We will group observations by location and time before assigning a reporting country to each incident. A global total will count each incident once.

## 4. Data Sources

| Dataset | Source | Data Type |
|---|---|---|
| Active fire detections | NASA FIRMS | Point |
| Country boundaries | OpenStreetMap | Polygon |
| Response teams | Synthetic data | Point |
| Assignments | Synthetic data | Relational |
| Field reports | Synthetic data | Relational |

We plan to import worldwide NOAA-20 VIIRS detections from NASA FIRMS for January–December 2025 in monthly batches. A coverage log will identify incomplete periods. Missing data will remain distinct from zero detections.

## 5. Sustainable Development Goals

### SDG 11 - Sustainable Cities and Communities

Target 11.5 aims to reduce the negative impacts of disasters.

The system supports disaster management through spatial monitoring, incident verification and response coordination.

Indicator 11.5.3 concerns damage to critical infrastructure and disruptions to basic services. Field reports will include information about these impacts where available.

Synthetic impact records will only demonstrate the reporting process.

## 6. Mini-World

The system represents the relationship between satellite observations, potential fire incidents, response teams, assignments and field reports.

Multiple satellite detections may belong to a single incident. Each verified incident may receive multiple team assignments. Response teams can participate in different incidents at different times.

## 7. Actors and Stakeholders

| Actor | Responsibility |
|---|---|
| GIS Analyst | Manage satellite data and perform spatial analysis. |
| Response Coordinator | Verify incidents and assign available teams. |
| Field Team | Update task status and submit field reports. |
| Researcher | Analyze historical incidents and response performance. |

## 8. Functional Requirements

| ID | Requirement |
|---|---|
| FR01 | Import NASA FIRMS satellite detections. |
| FR02 | Store WGS 84 coordinates and UTC acquisition times. |
| FR03 | Group nearby detections across country and month boundaries using distance and time. |
| FR04 | Verify or dismiss potential fire incidents. |
| FR05 | Manage response team locations and availability. |
| FR06 | Rank available teams with the required capability and service area by geodesic distance. |
| FR07 | Create and manage team assignments. |
| FR08 | Record field observations and incident outcomes. |
| FR09 | Summarize detections, distinct incidents and simulated response times by country, continent and month. |
| FR10 | Visualize spatial data and query results in QGIS. |

## 9. Non-Functional Requirements

- Spatial data integrity and consistency.
- Efficient spatial queries using spatial indexes.
- Prevention of duplicate records.
- Preservation of data sources and timestamps.
- Separation of real and synthetic records.
- Prevention of conflicting team assignments.
- Geodesic distance calculations in metres.

## 10. Database Entities

| Entity | Description |
|---|---|
| satellite_detection | Satellite observations and thermal anomaly information. |
| fire_incident | Potential and verified fire events. |
| response_team | Simulated locations, service countries, capabilities and availability. |
| assignment | Relationships between incidents and response teams. |
| field_report | Field observations, verification results and reported impacts. |

At least 200 synthetic records will be generated for each database table. Real satellite observations will also be integrated into the database.

## 11. Planned Spatial Queries

1. Which satellite detections are spatially and temporally related?
2. Which verified fire incidents have no assigned response team?
3. What is the nearest available and suitable team for each incident?
4. How many distinct incidents were recorded by country, continent and month during comparable periods?
5. What is the average simulated response time by region?
6. Which incidents remain unresolved?
7. Which field reports indicate infrastructure damage?

## 12. Legal and Ethical Considerations

NASA FIRMS data will be used according to its data usage and citation guidelines. OpenStreetMap contributors will be credited according to the Open Database License.

The project applies data minimization throughout the study. Türkiye’s Law No. 6698 is a national example. Any future use of personal records would require a separate review of the rules in each relevant jurisdiction.

Response teams and personnel records will be synthetic. Personal information and individual movement histories will not be collected.

Satellite detections will require verification before being classified as confirmed incidents. Simulated results will be clearly identified.

## 13. Technologies

- PostgreSQL
- PostGIS
- QGIS
- Python
- GitHub

## 14. System Design

- Entity-Relationship Diagram
- Use Case Diagram
- State Machine Diagram
- Sequence Diagram

## 15. References

- [NASA FIRMS](https://firms.modaps.eosdis.nasa.gov/)
- [NASA FIRMS Archive](https://firms.modaps.eosdis.nasa.gov/download/)
- [United Nations SDG 11](https://sdgs.un.org/goals/goal11)
- [OpenStreetMap](https://www.openstreetmap.org/copyright)
- [Personal Data Protection Law](https://www.aile.gov.tr/kvkk/mevzuat/)

## 16. Detailed System Design

[View System Design and Requirements](docs/design/README.md)

- Entity-Relationship Diagram
- Use Case Diagram
- State Machine Diagram
- Sequence Diagram
- Functional Requirements
- Research Findings and Design Decisions

## 17. Related Literature

Coşkuner, K. A. (2022). Assessing the performance of MODIS and VIIRS active fire products in the monitoring of wildfires: a case study in Turkey.

iForest - Biogeosciences and Forestry, 15, 85–94.

[Research Article](https://doi.org/10.3832/ifor3754-015)

Schroeder, W., Oliva, P., Giglio, L., & Csiszar, I. A. (2014). [The New VIIRS 375 m active fire detection data product — Algorithm description and initial assessment](https://doi.org/10.1016/j.rse.2013.12.008). *Remote Sensing of Environment*, 143, 85–96.

The global evaluation found that detection errors varied even within a confidence class. The system therefore retains the original confidence flag and records the review decision separately. The [design document](docs/design/README.md) explains how the Türkiye case study complements this global assessment.

## 18. Database Implementation and Spatial Analysis

The PostgreSQL/PostGIS database consists of five relational tables.

- 60,586 real NASA FIRMS satellite observations
- 33,054 candidate fire incidents
- 18 cross-border candidate groups
- At least 200 synthetic records per table
- 11 SQL analysis queries

Satellite observations were grouped using a spatial threshold of 1 km and a temporal threshold of 6 hours.

The current prototype uses a global observation sample from 21–22 December 2026. Emergency response operations are simulated.

### Documentation

- [Database Implementation](week3/README.md)
- [Database Schema](week3/schema.sql)
- [Data Preparation](week3/prepare.py)
- [SQL Queries](week3/queries.sql)
- [Query Results](week3/query_results.txt)
- [Database Validation](week3/checks.sql)

## 19. Spatial Visualization

The spatial distribution of satellite-based fire candidates was visualized using QGIS and OpenStreetMap.

### 19.1. Global Fire Candidate Distribution

The map displays 33,054 candidate fire events derived from 60,586 NOAA-20 VIIRS satellite observations.

![Global Fire Distribution](week3/maps/global_fire_candidates.png)

### 19.2. Global Fire Density Analysis

The heatmap illustrates the relative spatial concentration of candidate fire events. Red areas represent higher concentrations, while yellow areas represent lower concentrations.

![Global Fire Heatmap](week3/maps/global_fire_heatmap.png)

### 19.3. Initial Findings

- Central African Republic recorded 6,687 candidate events.
- South Sudan recorded 3,911 candidate events.
- Nigeria recorded 2,234 candidate events.
- 18 candidate groups contained observations from multiple countries.

The results represent observations collected between 21 and 22 December 2026. The density map represents candidate event concentration rather than fire intensity.

### Map Data

- Satellite Data: NASA FIRMS NOAA-20 VIIRS
- Basemap: © OpenStreetMap contributors
- Coordinate Reference System: WGS 84 (EPSG:4326)
- Software: QGIS and PostgreSQL/PostGIS

[QGIS Project](week3/maps/global_fire_analysis.qgz)

[GeoJSON Dataset](week3/maps/global_fire_candidates.geojson)

[OpenStreetMap Copyright](https://www.openstreetmap.org/copyright)

## 20. Final Report

[Download Final Project Report (PDF)](report/Burak_Ucuncu_2220674009_GMT352.pdf)
