# Satellite-Based Fire Alert Verification and Response Management in Türkiye

GMT352 - Geographical Information Systems Final Project

Hacettepe University  
Department of Geomatics Engineering

## 1. Problem Definition

Satellite sensors detect thermal anomalies across large geographical areas. However, multiple detections may represent the same fire event, and some thermal anomalies may originate from industrial activities or other heat sources.

The main problem is identifying potential fire incidents, verifying satellite observations and coordinating available response teams efficiently.

## 2. Project Objectives

- Collect satellite-based fire detections across Türkiye.
- Group spatially and temporally related detections.
- Identify potential fire incidents.
- Support incident verification.
- Identify the nearest available and suitable response team.
- Monitor assignments and response times.
- Visualize fire incidents and spatial patterns using GIS.

## 3. Study Area

The study area covers all 81 provinces of Türkiye.

The system will support national, provincial and district-level spatial analysis.

## 4. Data Sources

| Dataset | Source | Data Type |
|---|---|---|
| Active fire detections | NASA FIRMS | Point |
| Administrative boundaries | OpenStreetMap | Polygon |
| Response teams | Synthetic data | Point |
| Assignments | Synthetic data | Relational |
| Field reports | Synthetic data | Relational |

Archived VIIRS NOAA-20 observations from 2025 are planned as the primary satellite dataset.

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
| FR02 | Store geographical coordinates and acquisition times. |
| FR03 | Group related detections using spatial and temporal criteria. |
| FR04 | Verify or dismiss potential fire incidents. |
| FR05 | Manage response team locations and availability. |
| FR06 | Calculate distances between incidents and suitable teams. |
| FR07 | Create and manage team assignments. |
| FR08 | Record field observations and incident outcomes. |
| FR09 | Calculate response durations and regional statistics. |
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
| response_team | Team locations, capabilities and availability. |
| assignment | Relationships between incidents and response teams. |
| field_report | Field observations, verification results and reported impacts. |

At least 200 synthetic records will be generated for each database table. Real satellite observations will also be integrated into the database.

## 11. Planned Spatial Queries

1. Which satellite detections are spatially and temporally related?
2. Which verified fire incidents have no assigned response team?
3. What is the nearest available and suitable team for each incident?
4. Which regions have the highest number of recorded incidents?
5. What is the average simulated response time by region?
6. Which incidents remain unresolved?
7. Which field reports indicate infrastructure damage?

## 12. Legal and Ethical Considerations

NASA FIRMS data will be used according to its data usage and citation guidelines. OpenStreetMap contributors will be credited according to the Open Database License.

The project will follow the data minimization principles of Turkish Personal Data Protection Law No. 6698.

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
