INSERT INTO fire_incident
SELECT id,ST_SetSRID(ST_MakePoint(x,y),4326),country,continent,border,t,'candidate','unrated','unrated',NULL,NULL,NULL,'derived' FROM raw_event;
INSERT INTO satellite_detection
SELECT id,event_id,k,s,v,t,ST_SetSRID(ST_MakePoint(x,y),4326),c,'observed' FROM raw_point;
WITH sample AS (
 SELECT i, (i-1)%5+1 AS j, timestamptz '2025-07-01 00:00+00'+i*interval '6 hours' AS t
 FROM generate_series(1,300) i)
INSERT INTO fire_incident
SELECT i,ST_SetSRID(ST_MakePoint((ARRAY[32.85,-3.7,151.2,-46.63,28.04])[j]+(i%17-8)*0.006,
 (ARRAY[39.93,40.42,-33.87,-23.55,-26.20])[j]+(i%13-6)*0.006),4326),
 (ARRAY['Turkey','Spain','Australia','Brazil','South Africa'])[j],
 (ARRAY['Asia','Europe','Oceania','South America','Africa'])[j],false,t,
 CASE WHEN i<=200 THEN 'closed' WHEN i<=220 THEN 'in_response' WHEN i<=250 THEN 'verified' WHEN i<=275 THEN 'dismissed' ELSE 'under_review' END,
 CASE WHEN i%3=0 THEN 'high' ELSE 'normal' END,
 CASE WHEN i%2=0 THEN 'ground' ELSE 'aerial' END,
 CASE WHEN i<=250 THEN 'Simulated confirmation' WHEN i<=275 THEN 'Simulated industrial source' END,
 CASE WHEN i<=275 THEN t+interval '10 min' END,CASE WHEN i<=200 THEN t+interval '120 min' END,'synthetic' FROM sample;
INSERT INTO satellite_detection
SELECT incident_id*2+n,incident_id,'demo/'||incident_id||'/'||n,'DEMO','demo',first_seen_at+n*interval '5 minutes',ST_Translate(anchor,n*0.001,0),'nominal','synthetic'
FROM fire_incident CROSS JOIN generate_series(0,1) n WHERE origin='synthetic';
INSERT INTO response_team SELECT incident_id,reporting_country,required_capability,ST_Translate(anchor,0.02,0.01),incident_id<=240,'synthetic'
FROM fire_incident WHERE incident_id<=250;
INSERT INTO assignment SELECT incident_id,incident_id,incident_id,CASE WHEN incident_id<=200 THEN 'completed' ELSE 'en_route' END,
 first_seen_at+interval '30 min',CASE WHEN incident_id<=200 THEN first_seen_at+(40+incident_id%31)*interval '1 min' END,
 CASE WHEN incident_id<=200 THEN first_seen_at+interval '100 min' END,'synthetic' FROM fire_incident WHERE incident_id<=220;
INSERT INTO field_report SELECT assignment_id+n*1000,assignment_id,ended_at-(1-n)*interval '10 min',
 CASE WHEN n=1 THEN 'Simulation complete' ELSE 'Simulated inspection' END,n=1,
 CASE WHEN assignment_id%4=0 THEN 'cut-'||assignment_id END,
 CASE WHEN assignment_id%4=0 THEN 'electricity' END,'verified','synthetic'
 FROM assignment CROSS JOIN generate_series(0,1)n WHERE status='completed';
CREATE INDEX detections_geo ON satellite_detection USING gist(location);
CREATE INDEX detection_time ON satellite_detection(acquired_at);
CREATE INDEX detection_event ON satellite_detection(incident_id);
CREATE INDEX incident_geo ON fire_incident USING gist(anchor);
CREATE INDEX team_geo ON response_team USING gist((location::geography));
CREATE VIEW firms_observed AS SELECT * FROM satellite_detection WHERE origin='observed';
CREATE VIEW candidate_events AS SELECT * FROM fire_incident WHERE origin='derived';
CREATE VIEW simulated_events AS SELECT * FROM fire_incident WHERE origin='synthetic';
