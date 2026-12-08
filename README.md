# Access to Public Green Spaces in Türkiye

GMT352 - Geographical Information Systems Final Project  
Hacettepe University, Department of Geomatics Engineering

## Problem Definition

The total area of parks does not show how close they are to residential locations. This project will develop a spatial database to examine park distribution across Türkiye and identify residential sample locations with limited proximity to public green spaces. The results will support comparisons at national, provincial and district levels and help planners identify places for further investigation. Comparisons will include information about data coverage and sampling limitations.

## Study Area and Scope

The study covers Türkiye and all 81 provinces. Licensed national, provincial and district boundaries will define the analysis and reporting units. Residential sample points will be distributed across settlements throughout the country. Processing may run in spatial batches, while nearest-park searches will use the nationwide park inventory across provincial and district boundaries.

The inventory will focus on public parks and green spaces with documented public use. Forests, agricultural land and private gardens will not automatically be classified as public parks. Data coverage and source dates will be recorded for each reporting area.

The first version will calculate direct geodesic distances to park polygons in metres. Walking routes, travel times, park quality and accessibility for people with disabilities are outside this initial analysis. Public access will be recorded as documented, restricted or unverified. Restricted and unverified parks will be excluded from the main analysis and reported separately.

## Sustainable Development Goal

The project supports SDG 11, Sustainable Cities and Communities, particularly Target 11.7 on access to inclusive green and public spaces [1].

Indicator 11.7.1 concerns the share of urban area available for public use. Its metadata also describes population access within 400 metres walking distance along a street network [2].

Our contribution will be a nationwide spatial inventory of parks, recorded public-access evidence and a reproducible proximity analysis. A configurable 400-metre geodesic proximity threshold will be used for initial screening. We will report the percentage of evaluated sample points within that threshold. This is a sample-based proximity measure, rather than a population percentage or an official calculation of Indicator 11.7.1. Urban results will be reported separately when a suitable settlement classification is available.

## Mini-World and Stakeholders

The mini-world includes park polygons, their public-access information, administrative boundaries, residential sample points and the results of proximity assessments across Türkiye.

| Stakeholder | Use of the system |
|---|---|
| Municipal planner | Compare park provision and identify areas for further investigation. |
| Regional or national analyst | Compare provincial and district summaries while considering data coverage and sample distribution. |
| GIS analyst | Prepare data, manage the database, run queries and produce maps. |
| Residents | View exported maps and understand local park proximity. |

## Initial Functional Requirements

| ID | Requirement |
|---|---|
| FR01 | Import real park polygons covering Türkiye and licensed administrative boundaries, preserving source identifiers. |
| FR02 | Store residential sample points distributed across the country without identifying residents. |
| FR03 | Record each park's access status and the evidence supporting that status. |
| FR04 | Find the nearest eligible park and calculate its minimum geodesic distance from each sample point in metres. |
| FR05 | Classify points using a configurable proximity threshold, initially 400 metres. |
| FR06 | Summarise distances, nearby park counts and the percentage of sample points within the threshold at national, provincial and district levels. |
| FR07 | Export query results and map layers for QGIS. |
| FR08 | Store source dates, analysis settings and whether each record is real, synthetic or derived. |
| FR09 | Report sample counts, data coverage and unverified access information for each province and district. |
| FR10 | Process the nationwide dataset in reproducible batches without limiting nearest-park searches to administrative reporting boundaries. |

## Initial Data and Quality Requirements

- Use PostgreSQL/PostGIS with primary keys, foreign keys, geometry checks and spatial indexes.
- Use geodesic calculations for nationwide distance measurements. Apply suitable local projected coordinate reference systems where needed for mapping or local analysis.
- Document the national study boundary, administrative reporting units, dataset versions and access-status decisions.
- Integrate at least one real dataset and provide at least 200 artificial records per implemented table for the final database demonstration.
- Keep synthetic test records separate from analyses presented as real-world findings.
- Prepare at least five queries linked to stakeholder needs.
- Report missing or unverified data without treating it as proof that a park does not exist.
- Report sample distribution and data coverage alongside regional comparisons. Sample-point percentages will not be interpreted as population percentages.

## Legal and Ethical Considerations

OpenStreetMap is a candidate source. Its data is licensed under the ODbL. Maps and reports using it will credit OpenStreetMap contributors and link to the licence information; any shared adapted database will follow the applicable ODbL requirements [3]. Other sources will be checked separately before use.

The project will not collect names, contact details, individual movement histories or household identities. Residential points will represent anonymous spatial samples or synthetic locations. This design follows the data-minimisation principle in Article 4 of Law No. 6698 [4].

Synthetic records will be labelled. Results will not be presented as evidence about the behaviour of individual residents. Proximity alone will not be used to claim that a park is safe, open, usable or accessible to every population group.

## Planned Tools

- PostgreSQL and PostGIS
- QGIS
- Python
- GitHub

## Project Schedule

| Date | Milestone |
|---|---|
| 8 December 2026 | Active GitHub repository, problem definition, SDG review, legal and ethical considerations, initial requirements. |
| 15 December 2026 | Refined requirements, ER diagram and three additional design diagrams. |
| 22 December 2026 | Database implementation, sample records and queries. |
| 27 December 2026, 23:59 | Final report, maximum 10 pages, submitted to HADI. |

A relevant Scopus-indexed paper will be selected and its findings will be connected to the final design.

## References

1. [United Nations - Goal 11](https://sdgs.un.org/goals/goal11)
2. [UN Statistics Division - SDG Indicator 11.7.1 Metadata](https://unstats.un.org/sdgs/metadata/files/Metadata-11-07-01.pdf)
3. [OpenStreetMap - Copyright and Licence](https://www.openstreetmap.org/copyright)
4. [Law No. 6698 - Personal Data Protection Law](https://www.aile.gov.tr/kvkk/mevzuat/)
