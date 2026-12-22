SET search_path=fire,public;
CREATE TEMP VIEW row_counts AS
SELECT 'satellite_detection' AS table_name,count(*) FILTER(WHERE origin='synthetic') AS simulated,count(*) AS total FROM satellite_detection
UNION ALL SELECT 'fire_incident',count(*) FILTER(WHERE origin='synthetic'),count(*) FROM fire_incident
UNION ALL SELECT 'response_team',count(*),count(*) FROM response_team
UNION ALL SELECT 'assignment',count(*),count(*) FROM assignment
UNION ALL SELECT 'field_report',count(*),count(*) FROM field_report;
SELECT * FROM row_counts;
SELECT (SELECT count(*) FROM firms_observed) AS observations,count(*) AS candidates,count(*) FILTER(WHERE cross_border) AS cross_border FROM candidate_events;
DO $$
BEGIN
 IF EXISTS (SELECT FROM row_counts WHERE simulated<200) OR NOT EXISTS(SELECT FROM firms_observed) THEN RAISE EXCEPTION 'Missing records'; END IF;
 IF EXISTS (SELECT FROM satellite_detection d LEFT JOIN fire_incident i USING(incident_id)
 WHERE i.incident_id IS NULL OR (d.origin='observed')<>(i.origin='derived')
 OR NOT ST_DWithin(d.location::geography,i.anchor::geography,1000)
 OR d.acquired_at NOT BETWEEN i.first_seen_at AND i.first_seen_at+interval '6 hours') THEN RAISE EXCEPTION 'Invalid grouping'; END IF;
 IF EXISTS (SELECT FROM assignment a JOIN fire_incident i USING(incident_id) JOIN response_team t USING(team_id)
 WHERE i.origin<>'synthetic' OR t.capability<>i.required_capability OR t.service_country<>i.reporting_country OR a.assigned_at<i.reviewed_at) THEN RAISE EXCEPTION 'Invalid assignment'; END IF;
END $$;
DROP VIEW row_counts;
