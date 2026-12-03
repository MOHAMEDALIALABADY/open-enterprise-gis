# Shortcuts for the open enterprise GIS stack. Run 'make help' to list them.
SHELL := /bin/sh
.DEFAULT_GOAL := help

help:  ## show this list
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  %-14s %s\n", $$1, $$2}'

env:  ## create .env with new random passwords (never overwrites)
	sh scripts/gen-env.sh

config:  ## validate docker-compose.yml (needs a .env file)
	docker compose config --quiet && echo 'compose file is valid'

up:  ## start the core stack and wait until services are healthy
	docker compose up -d --wait

down:  ## stop the containers (data is kept)
	docker compose --profile qgis down

ps:  ## show container status and health
	docker compose --profile qgis ps

logs:  ## follow the logs
	docker compose --profile qgis logs -f --tail=100

load-sample:  ## load the sample table and publish it in GeoServer
	sh scripts/load-sample.sh

check:  ## smoke-test the public endpoints
	sh scripts/check.sh

qgis-up:  ## start the optional QGIS Server as well
	docker compose --profile qgis up -d --wait

clean:  ## DELETE all data (database and GeoServer volumes), asks first
	@printf 'This deletes the database and GeoServer data for good. Type yes to continue: '; read ans; if [ "$$ans" = yes ]; then docker compose --profile qgis down -v; else echo 'Cancelled.'; fi

.PHONY: help env config up down ps logs load-sample check qgis-up clean
