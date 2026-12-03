#!/bin/sh
# Smoke test of the public endpoints through the proxy. Prints OK or FAIL per check.
# The sample-layer checks need 'make load-sample' to have run first.
cd "$(dirname "$0")/.." || exit 1

if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi

BASE="http://localhost:${HTTP_PORT:-8080}"
failed=0

check() {
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 30 "$BASE$1")
  if [ "$code" = "200" ]; then
    echo "OK    $1"
  else
    echo "FAIL  $1 (HTTP $code)"
    failed=1
  fi
}

check /healthz
check /
check "/geoserver/web/"
check "/geoserver/rest/about/version.json"
check "/geoserver/demo/wms?service=WMS&version=1.3.0&request=GetCapabilities"
check "/geoserver/gwc/service/wmts?REQUEST=GetCapabilities"
check /tiles/index.json

if [ "$failed" = "0" ]; then
  echo "All checks passed."
else
  echo "Some checks failed. Run: make ps   and   make logs"
fi
exit "$failed"
