# Global fire alerts | Database prototype

GMT352 · 22 December 2026

[ER diagram and workflows](../docs/design/README.md)

## Reproduce

Start PostgreSQL with PostGIS available. From the repository root, run once in a new database with permission to install the extension.

```sh
createdb gmt352_fire && psql -X -d gmt352_fire -f week3/install.sql
psql -X -v ON_ERROR_STOP=1 -P pager=off -d gmt352_fire -f week3/queries.sql
```

The installer uses a single transaction. It stops if the fire schema already exists. Recheck counts with psql -X -d gmt352_fire -f week3/checks.sql in a fresh session.

## Data and method

[ NASA FIRMS ](https://firms.modaps.eosdis.nasa.gov/) provided the [NOAA-20 VIIRS C2 global feed](https://firms.modaps.eosdis.nasa.gov/data/active_fire/noaa-20-viirs-c2/csv/J1_VIIRS_C2_Global_24h.csv). We acknowledge NASA LANCE, ESDIS and FIRMS. The feed changes over time. The included firms_snapshot.csv covers 21 December 2026 00:05 through 22 December 2026 07:16 UTC. This pilot cannot support annual estimates. The planned 2025 archive analysis remains open.

The importer removes duplicate platform, UTC time and coordinate combinations. Each observation joins the closest eligible earlier anchor within 1 km and six hours or starts a candidate. The first point fixes the reporting country and continent using [Natural Earth Admin 0, 1:10m](https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_admin_0_countries.geojson), public domain. Ambiguous and unmatched points are Unassigned. A flag marks known country differences from a known anchor. Boundary resolution and the short observation window can affect grouping.

The optional rebuild uses Python 3 with Shapely 2 and pyproj 3. Save the linked boundary as countries.json in week3 and run the following from week3 before installing into a fresh database.

```sh
python3 prepare.py countries.json firms_snapshot.csv
```

SHA-256 for the boundary file is 239eec57ac17f100a11e2536cffc56752c318b50ae765b0918ff7aab4ce8f255. The CSV hash is 36f5131c552db3ddb7b7d521ad327cdee159deda0e2d98fb37a7d3e9b4109db0.

## Initial results

The firms_observed view contains 60,586 satellite observations. The candidate_events view contains 33,054 possible events, including 18 flagged for border review. These are thermal signals that require verification. The largest group contains 16 detections within 898.1 m of its anchor in South Africa. Counting pixels individually would inflate the number of candidate events.

The simulated_events view isolates 300 fictional incidents. The other synthetic records comprise 600 detections, 250 teams, 220 assignments and 400 reports. The origin column identifies each record.

Queries 1 and 4 examine candidate groups and monthly country counts. The remaining queries test simulated operations. Queries 2 and 3 show high-priority reviews and eligible teams. Distance is straight-line and the same team can appear in several recommendations. Queries 5–7 show a mean of 24.48 minutes from assignment to arrival across 200 arrivals, 20 active assignments without a final report and 50 distinct electricity interruptions across 100 reports. Queries 8–11 list verified cases awaiting assignment, regional response times, unresolved cases and reports linked to interruptions. Simulated results cannot measure real emergency performance.
