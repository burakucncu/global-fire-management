SET search_path=fire,public;
SET TIME ZONE 'UTC';
SELECT i.incident_id,i.reporting_country,i.first_seen_at,count(*) AS observations,
 round(max(ST_Distance(i.anchor::geography,d.location::geography))::numeric,1) AS radius_m
FROM candidate_events i JOIN firms_observed d USING(incident_id)
GROUP BY 1,2,3 ORDER BY observations DESC,1 LIMIT 10;

SELECT reporting_country,count(*) AS pending_high_priority FROM simulated_events
WHERE priority='high' AND status='under_review' GROUP BY 1 ORDER BY 1;

SELECT i.incident_id,i.reporting_country,b.team_id,round(b.metres::numeric) AS distance_m
FROM simulated_events i LEFT JOIN LATERAL (
 SELECT t.team_id,ST_Distance(t.location::geography,i.anchor::geography) AS metres FROM response_team t
 WHERE t.on_duty AND t.service_country=i.reporting_country AND t.capability=i.required_capability
 AND NOT EXISTS (SELECT FROM assignment a WHERE a.team_id=t.team_id AND a.ended_at IS NULL)
 ORDER BY metres,t.team_id LIMIT 1) b ON true
WHERE i.status='verified' AND NOT i.cross_border AND i.reporting_country<>'Unassigned' ORDER BY 1;

SELECT to_char(first_seen_at,'YYYY-MM') AS utc_month,reporting_continent,reporting_country,count(*) AS candidates
FROM candidate_events GROUP BY 1,2,3 ORDER BY 4 DESC,2,3 LIMIT 10;

SELECT count(*) AS arrivals,round(avg(extract(epoch FROM arrived_at-assigned_at)/60),2) AS mean_minutes
FROM assignment WHERE arrived_at IS NOT NULL;

SELECT count(*) AS open_without_final_report FROM assignment a WHERE ended_at IS NULL
AND NOT EXISTS (SELECT FROM field_report f WHERE f.assignment_id=a.assignment_id AND f.is_final);

SELECT service_type,count(*) AS reports,count(DISTINCT disruption_key) AS distinct_disruptions
FROM field_report WHERE evidence_status='verified' AND disruption_key IS NOT NULL GROUP BY 1;

SELECT reporting_country,array_agg(incident_id ORDER BY incident_id) AS unassigned_verified
FROM simulated_events i WHERE status='verified' AND NOT EXISTS
(SELECT FROM assignment a WHERE a.incident_id=i.incident_id)
GROUP BY 1 ORDER BY 1;

SELECT reporting_country,round(avg(extract(epoch FROM arrived_at-assigned_at)/60),2) AS mean_minutes
FROM assignment JOIN simulated_events USING(incident_id) WHERE arrived_at IS NOT NULL GROUP BY 1 ORDER BY 1;

SELECT status,count(*) AS unresolved,array_agg(incident_id ORDER BY incident_id) AS incident_ids
FROM simulated_events WHERE status NOT IN ('closed','dismissed') GROUP BY 1 ORDER BY 1;

SELECT disruption_key,service_type,array_agg(report_id ORDER BY report_id) AS affected_report_ids
FROM field_report WHERE evidence_status='verified' AND disruption_key IS NOT NULL GROUP BY 1,2 ORDER BY 1 LIMIT 10;
