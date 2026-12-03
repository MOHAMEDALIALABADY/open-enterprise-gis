#!/bin/sh
# Runs once, when the database volume is first created (PostgreSQL image init hook).
# Creates a read-only role for GeoServer and pg_tileserv, so they never use the admin account.
set -eu

: "${READER_USER:?READER_USER is not set}"
: "${READER_PASSWORD:?READER_PASSWORD is not set}"

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<EOF
CREATE ROLE "$READER_USER" LOGIN PASSWORD '$READER_PASSWORD';
GRANT CONNECT ON DATABASE "$POSTGRES_DB" TO "$READER_USER";
GRANT USAGE ON SCHEMA public TO "$READER_USER";
GRANT SELECT ON ALL TABLES IN SCHEMA public TO "$READER_USER";
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO "$READER_USER";
EOF
