#!/bin/sh
# Runs INSIDE the GeoServer container. scripts/load-sample.sh pipes it in with: sh -s
# It creates workspace "demo" and a PostGIS store that reads the sample table with the
# read-only role, then publishes the layer demo:sample_capitals. Safe to run more than once.
set -eu

REST="http://localhost:8080/geoserver/rest"
AUTH="${GEOSERVER_ADMIN_USER}:${GEOSERVER_ADMIN_PASSWORD}"

status() { curl -s -o /dev/null -w '%{http_code}' -u "$AUTH" "$@"; }
post() { status -X POST -H 'Content-Type: application/json' -d "$1" "$2"; }

echo "Waiting for GeoServer to answer the REST API..."
i=0
while [ "$(status "$REST/about/version.json")" != "200" ]; do
  i=$((i + 1))
  if [ "$i" -gt 60 ]; then
    echo "GeoServer did not become ready in time."
    exit 1
  fi
  sleep 5
done

if [ "$(status "$REST/workspaces/demo")" = "404" ]; then
  echo "workspace demo: HTTP $(post '{"workspace": {"name": "demo"}}' "$REST/workspaces")"
fi

store_json() {
cat <<EOF
{"dataStore": {"name": "gis_postgis", "type": "PostGIS", "enabled": true,
  "connectionParameters": {"entry": [
    {"@key": "dbtype", "\$": "postgis"},
    {"@key": "host", "\$": "db"},
    {"@key": "port", "\$": "5432"},
    {"@key": "database", "\$": "${POSTGRES_DB}"},
    {"@key": "schema", "\$": "public"},
    {"@key": "user", "\$": "${READER_USER}"},
    {"@key": "passwd", "\$": "${READER_PASSWORD}"},
    {"@key": "Expose primary keys", "\$": "true"},
    {"@key": "Loose bbox", "\$": "true"},
    {"@key": "validate connections", "\$": "true"}
  ]}}}
EOF
}

STORE="$REST/workspaces/demo/datastores/gis_postgis"
if [ "$(status "$STORE.json")" = "404" ]; then
  JSON=$(store_json)
  echo "PostGIS store: HTTP $(post "$JSON" "$REST/workspaces/demo/datastores")"
fi

LAYER="$REST/workspaces/demo/datastores/gis_postgis/featuretypes/sample_capitals"
if [ "$(status "$LAYER.json")" = "404" ]; then
  echo "layer sample_capitals: HTTP $(post '{"featureType": {"name": "sample_capitals", "nativeName": "sample_capitals", "srs": "EPSG:4326"}}' "$REST/workspaces/demo/datastores/gis_postgis/featuretypes")"
fi

echo "layer demo:sample_capitals status: HTTP $(status "$LAYER.json")"
