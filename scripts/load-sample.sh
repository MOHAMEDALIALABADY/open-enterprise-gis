#!/bin/sh
# Loads the sample table into PostGIS and publishes it through GeoServer.
# Run after 'make up'. Safe to run more than once.
set -eu
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
  echo "No .env file yet. Run: make env"
  exit 1
fi

# Load .env into this shell so the values can be passed into the containers (never printed).
set -a
. ./.env
set +a

echo "1/2 Loading the sample table into PostGIS..."
docker compose exec -T db psql -v ON_ERROR_STOP=1 -q \
  -U "$POSTGRES_USER" -d "$POSTGRES_DB" < data/sample/sample_capitals.sql

echo "2/2 Publishing it in GeoServer (workspace 'demo')..."
docker compose exec -T \
  -e POSTGRES_DB -e READER_USER -e READER_PASSWORD \
  -e GEOSERVER_ADMIN_USER -e GEOSERVER_ADMIN_PASSWORD \
  geoserver sh -s < scripts/geoserver-setup.sh

echo "Done. Check with: make check"
