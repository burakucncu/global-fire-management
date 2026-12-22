\set ON_ERROR_STOP on
BEGIN;
\ir schema.sql
\ir observations.sql
\ir load.sql
\ir checks.sql
COMMIT;
