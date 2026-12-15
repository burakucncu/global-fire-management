# Global fire alert verification and response management

GMT352 · System design · 15 December 2026

## Scope and evidence

A GIS analyst reviews satellite observations worldwide. A response coordinator decides which candidates have enough evidence for a simulated assignment. Field teams report findings, and researchers compare outcomes. The study uses archived [NASA FIRMS](https://firms.modaps.eosdis.nasa.gov/download/) NOAA-20 VIIRS detections for 2025 as its planned observation source. All team locations, reviews, impacts and assignments in the demonstration are simulated.

For example, three nearby pixels from one overpass can produce one candidate. The analyst can split the group if the observations refer to different sources. Until a coordinator records evidence, the case stays under review. One candidate can receive several teams without multiplying the incident count.

## Global processing and reporting

- Import worldwide NOAA-20 VIIRS observations for 2025 in monthly batches. Use a spatial index and a UTC time index. Carry open groups across month boundaries and remove duplicated source records. Flag groups at the start and end of the study year as potentially incomplete.
- Apply the same distance and time tests across borders and the 180° meridian. A pair at 179.999° E and 179.999° W on the equator, five minutes apart, should meet the 1 km and 6-hour limits.
- Derive the reporting country from the first detection using a versioned country boundary layer. Assign a continent using a documented country lookup. Use one reporting continent per country. Keep ambiguous and unmatched cases in an unassigned category. Flag cross-border cases separately.
- Count distinct incidents by the UTC month of their first detection. Report raw observations separately by acquisition month. Reconcile country totals including unassigned incidents with the global count. Compare only periods with matching coverage.
- Each simulated team has one service country. Only on-duty, free teams with the required capability in the reporting country qualify. Cases with an unknown country or a cross-border flag need coordinator review before assignment. No automatic international dispatch is assumed.

## Research basis

[Schroeder et al. (2014)](https://doi.org/10.1016/j.rse.2013.12.008) assessed the VIIRS 375 m product globally. Their initial evaluation found variation in false detections. We retain the platform and confidence class for each observation and require a separate decision for each candidate. Their study used Suomi NPP. We do not assume its accuracy applies to NOAA-20 in 2025.


Coşkuner, K. A. (2022). [Assessing the performance of MODIS and VIIRS active fire products in the monitoring of wildfires: a case study in Turkey](https://doi.org/10.3832/ifor3754-015). *iForest – Biogeosciences and Forestry*, 15, 85–94. [University record and Scopus indexing](https://avesis.ktu.edu.tr/yayin/de0a4134-d852-498b-9714-3a97dd0183c4/assessing-the-performance-of-modis-and-viirs-active-fire-products-in-the-monitoring-of-wildfires-a-case-study-in-turkey).

The study compared MODIS and VIIRS S-NPP observations with ground records in Türkiye from 2015 to 2019. Detection rates varied across land cover types and increased with fire size. We therefore keep sensor observations separate from event decisions, retain source confidence and allow field reports to document evidence. A missing detection cannot rule out a fire. The study's rates cannot be transferred directly to NOAA-20 in 2025.

## Requirements and acceptance criteria

| ID | Rule | Check |
|---|---|---|
| FR01 | Import coordinates, acquisition time, platform, product version, confidence and a source key. | Reimporting the same file adds no duplicate observations. |
| FR02 | Suggest groups in time order using an initial 1 km radius and 6-hour window from the first detection. | A point must meet both limits. If several groups qualify, choose the closest anchor, then the lowest ID. |
| FR03 | Allow the analyst to split or merge proposed groups before review. | Each detection belongs to at most one incident. Preserve ungrouped observations. |
| FR04 | Require a coordinator decision with time and supporting evidence. | An uncertain candidate stays under review. A dismissed case keeps its observations. |
| FR05–06 | Rank eligible teams with matching service country and capability by distance to the incident anchor. | Check availability again at approval. Keep a verified case pending if no team qualifies. |
| FR07 | Prevent overlapping active tasks per team. | A second active assignment fails even if two coordinators submit concurrently. |
| FR08 | Record field findings and optional service disruptions. | Each report references an assignment. Closure requires a final report and no active tasks. |
| FR09 | Measure response from assignment to arrival. | Exclude missing arrivals and cancelled tasks. Reject arrival before assignment. |
| FR10 | Display observations, cases and simulated activity as separate QGIS layers. | Filter by date, status and origin. Count distinct incidents when joining multiple reports. |

The grouping limits are starting assumptions for this exercise. Compare 500 m and 1 km at the same time window and review sample groups before selecting a final setting. Use the earliest observation as the incident anchor, with detection ID as a tie-breaker. Preserve original acquisition times in UTC. Use EPSG:4326 points and PostGIS geography distances in metres. Direct distance does not predict travel time.

## 1. Entity–relationship diagram

```mermaid
erDiagram
    FIRE_INCIDENT o|--|{ SATELLITE_DETECTION : groups
    FIRE_INCIDENT ||--o{ ASSIGNMENT : receives
    RESPONSE_TEAM ||--o{ ASSIGNMENT : handles
    ASSIGNMENT ||--o{ FIELD_REPORT : generates
    SATELLITE_DETECTION {
        bigint detection_id PK
        bigint incident_id FK "nullable"
        text source_key UK
        text platform
        text product_version
        timestamptz acquired_at
        geometry location
        text confidence
        text origin
    }
    FIRE_INCIDENT {
        bigint incident_id PK
        geometry anchor
        text reporting_country
        text reporting_continent
        boolean cross_border
        timestamptz first_seen_at
        text status
        text priority
        text required_capability
        text evidence
        timestamptz reviewed_at
        timestamptz closed_at
        text origin
    }
    RESPONSE_TEAM {
        bigint team_id PK
        text service_country
        text capability
        geometry location
        boolean on_duty
        text origin
    }
    ASSIGNMENT {
        bigint assignment_id PK
        bigint incident_id FK
        bigint team_id FK
        text status
        timestamptz assigned_at
        timestamptz arrived_at
        timestamptz ended_at
        text origin
    }
    FIELD_REPORT {
        bigint report_id PK
        bigint assignment_id FK
        timestamptz observed_at
        text findings
        boolean is_final
        text disruption_key
        text service_type
        text evidence_status
        text origin
    }
```

An assignment connects a team to an incident. A report inherits both references through its assignment. Coordinator review evidence belongs to the incident and can be entered before a team is assigned. A team is available when on duty and free of active assignments.

## 2. Use case diagram

![Four actors and their responsibilities in the fire management system](use-case.svg)

## 3. State machine diagram

The diagram follows one incident. Assignment states are tracked separately. Assigned, en route and on site are active. Completed and cancelled release the team.

```mermaid
stateDiagram-v2
    [*] --> Candidate
    Candidate --> UnderReview : Analyst submits group
    UnderReview --> UnderReview : More evidence needed
    UnderReview --> Dismissed : Coordinator records dismissal reason
    UnderReview --> Verified : Coordinator records supporting evidence
    Verified --> InResponse : First assignment approved
    InResponse --> Verified : All tasks cancelled before completion
    InResponse --> Closed : Final report and no active tasks
    Dismissed --> [*]
    Closed --> [*]
```

Additional assignments during response leave the incident in the same state. If a completed task lacks a final report, the case stays open until the report arrives.

## 4. Sequence diagram

```mermaid
sequenceDiagram
    actor Analyst
    actor Coordinator
    participant GIS as GIS application
    participant DB as PostGIS
    actor Team as Field team
    Analyst->>GIS: Submit reviewed detection group
    GIS->>DB: Save case under review
    Coordinator->>GIS: Verify case with evidence
    GIS->>DB: Save decision and check service area and capability
    DB-->>GIS: Teams ranked by distance
    GIS-->>Coordinator: Show eligible teams
    alt No eligible team
        GIS-->>Coordinator: Keep case verified and pending
    else Team selected
        Coordinator->>GIS: Approve assignment
        GIS->>DB: Recheck and reserve team atomically
        alt Team already busy
            DB-->>GIS: Reject conflicting assignment
            GIS-->>Coordinator: Refresh available teams
        else Assignment saved
            DB-->>GIS: Return task ID and set case in response
            GIS-->>Team: Show simulated task
            Team->>GIS: Report arrival, findings and completion
            GIS->>DB: Save final report and complete task
            Coordinator->>GIS: Request closure
            GIS->>DB: Close only if all checks pass
            DB-->>GIS: Return current case status
            GIS-->>Coordinator: Display status
        end
    end
```

## Evaluation and data handling

Use at least 200 synthetic records in each of the five tables, with consistent foreign keys. Keep real detections, derived candidates and simulations identifiable. Store no personal contact information. Document product dates, licences and attribution. Only the analyst edits groups, the coordinator approves decisions, teams update their own tasks and researchers read summaries.

For [SDG 11.5.3](https://sdgs.un.org/goals/goal11), count distinct verified service disruption keys per incident and service type. Repeated reports about one interruption share a key. Synthetic results demonstrate the method and cannot establish actual disaster impacts.

| Query | User decision |
|---|---|
| Q1. Which observations meet both grouping limits? | Analyst reviews proposed cases. |
| Q2. Which verified high-priority cases lack a team? | Coordinator checks pending work. |
| Q3. Which suitable teams are nearest? | Coordinator reviews assignment options. |
| Q4. How many distinct incidents occur per country, continent and UTC month? | Researcher compares spatial patterns using administrative boundaries. |
| Q5. What is the mean assignment-to-arrival time by region? | Planner compares simulated delays and sample counts. |
| Q6. Which open cases have no final report? | Coordinator requests missing documentation. |
| Q7. Which verified disruptions appear in multiple field reports? | Researcher checks duplicate impact counts. |
