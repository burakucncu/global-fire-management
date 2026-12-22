CREATE EXTENSION IF NOT EXISTS postgis;
CREATE SCHEMA fire;
SET search_path=fire,public;
SET TIME ZONE 'UTC';
CREATE TABLE fire_incident(
 incident_id bigint PRIMARY KEY, anchor geometry(Point,4326) NOT NULL,
 reporting_country text NOT NULL, reporting_continent text NOT NULL, cross_border boolean NOT NULL,
 first_seen_at timestamptz NOT NULL, status text NOT NULL CHECK(status IN ('candidate','under_review','verified','in_response','closed','dismissed')),
 priority text NOT NULL, required_capability text NOT NULL, evidence text,
 reviewed_at timestamptz CHECK(reviewed_at>=first_seen_at), closed_at timestamptz CHECK(closed_at>=reviewed_at),
 origin text NOT NULL CHECK(origin IN ('derived','synthetic')),
 CHECK(status IN ('candidate','under_review') OR (reviewed_at IS NOT NULL AND evidence IS NOT NULL)),
 CHECK((status='closed')=(closed_at IS NOT NULL)));
CREATE TABLE satellite_detection(
 detection_id bigint PRIMARY KEY, incident_id bigint REFERENCES fire_incident,
 source_key text UNIQUE NOT NULL, platform text NOT NULL, product_version text NOT NULL,
 acquired_at timestamptz NOT NULL, location geometry(Point,4326) NOT NULL,
 confidence text NOT NULL, origin text NOT NULL CHECK(origin IN ('observed','synthetic')));
CREATE TABLE response_team(
 team_id bigint PRIMARY KEY, service_country text NOT NULL, capability text NOT NULL,
 location geometry(Point,4326) NOT NULL, on_duty boolean NOT NULL,
 origin text NOT NULL CHECK(origin='synthetic'));
CREATE TABLE assignment(
 assignment_id bigint PRIMARY KEY, incident_id bigint NOT NULL REFERENCES fire_incident,
 team_id bigint NOT NULL REFERENCES response_team, status text NOT NULL CHECK(status IN ('assigned','en_route','on_site','completed','cancelled')),
 assigned_at timestamptz NOT NULL, arrived_at timestamptz CHECK(arrived_at>=assigned_at),
 ended_at timestamptz CHECK(ended_at>=coalesce(arrived_at,assigned_at)),
 origin text NOT NULL CHECK(origin='synthetic'),
 CHECK((status IN ('completed','cancelled'))=(ended_at IS NOT NULL)),
 CHECK(status NOT IN ('completed','on_site') OR arrived_at IS NOT NULL));
CREATE UNIQUE INDEX one_active ON assignment(team_id) WHERE ended_at IS NULL;
CREATE TABLE field_report(
 report_id bigint PRIMARY KEY, assignment_id bigint NOT NULL REFERENCES assignment,
 observed_at timestamptz NOT NULL, findings text NOT NULL, is_final boolean NOT NULL,
 disruption_key text, service_type text, evidence_status text NOT NULL,
 origin text NOT NULL CHECK(origin='synthetic'));
CREATE TEMP TABLE raw_event(id bigint,x float8,y float8,t timestamptz,country text,continent text,border boolean) ON COMMIT DROP;
CREATE TEMP TABLE raw_point(id bigint,event_id bigint,k text,s text,v text,t timestamptz,x float8,y float8,c text) ON COMMIT DROP;
