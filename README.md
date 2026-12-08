# Access to Public Green Spaces in Ankara

GMT352 - Geographical Information Systems Final Project  
Hacettepe University, Department of Geomatics Engineering

## Problem Definition

The total area of parks does not show how close they are to residential locations. This project will develop a spatial database to examine park distribution and identify residential sample locations with limited proximity to public green spaces. The results will support comparisons within the study area and help planners identify places for further investigation.

## Study Area and Scope

The pilot area is Cankaya district in Ankara. A licensed district boundary will define the analysis extent. Residential sample points will be evaluated inside this boundary; nearby parks outside it will also be considered to reduce boundary effects.

The first version will calculate straight-line distances to park polygons. Walking routes, travel times, park quality and accessibility for people with disabilities are outside this initial analysis. Public access will be recorded as documented, restricted or unverified. Restricted and unverified parks will be excluded from the main analysis and reported separately.

## Sustainable Development Goal

The project supports SDG 11, Sustainable Cities and Communities, particularly Target 11.7 on access to inclusive green and public spaces [1].

Indicator 11.7.1 concerns the share of urban area available for public use. Its metadata also describes population access within 400 metres walking distance along a street network [2].

Our contribution will be a spatial inventory of parks, recorded public-access evidence and a reproducible proximity analysis. A configurable 400-metre straight-line threshold will be used for initial screening. We will report the percentage of evaluated sample points within that threshold. This is a sample-based proximity measure, rather than a population percentage or an official calculation of Indicator 11.7.1.

## Mini-World and Stakeholders

The mini-world includes park polygons, their public-access information, residential sample points and the results of proximity assessments within the pilot area.

| Stakeholder | Use of the system |
|---|---|
| Municipal planner | Compare park provision and identify areas for further investigation. |
| GIS analyst | Prepare data, manage the database, run queries and produce maps. |
| Residents | View exported maps and understand local park proximity. |

## Initial Functional Requirements

| ID | Requirement |
|---|---|
| FR01 | Import real park polygons and a licensed study boundary, preserving source identifiers. |
| FR02 | Store residential sample points without identifying residents. |
| FR03 | Record each park's access status and the evidence supporting that status. |
| FR04 | Find the nearest eligible park and calculate its minimum straight-line distance from each sample point in metres. |
| FR05 | Classify points using a configurable proximity threshold, initially 400 metres. |
| FR06 | Summarise distances, nearby park counts and the percentage of sample points within the threshold. |
| FR07 | Export query results and map layers for QGIS. |
| FR08 | Store source dates, analysis settings and whether each record is real, synthetic or derived. |

## Initial Data and Quality Requirements

- Use PostgreSQL/PostGIS with primary keys, foreign keys and geometry checks.
- Use a suitable projected coordinate reference system for metric calculations.
- Document the study boundary, dataset versions and access-status decisions.
- Integrate at least one real dataset and provide at least 200 artificial records per implemented table for the final database demonstration.
- Keep synthetic test records separate from analyses presented as real-world findings.
- Prepare at least five queries linked to stakeholder needs.
- Report missing or unverified data without treating it as proof that a park does not exist.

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
