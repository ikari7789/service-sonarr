#!/usr/bin/env bash
set -e

# Dump DB schema
docker compose exec postgres sh -c '/usr/bin/pg_dump --schema-only --username ${POSTGRES_USER} --schema-only "sonarr-main"' > ./setup/sonarr-main.sql
docker compose exec postgres sh -c '/usr/bin/pg_dump --schema-only --username ${POSTGRES_USER} --schema-only "sonarr-log"' > ./setup/sonarr-log.sql

# Stop postgres
docker compose down postgres

# Delete existing postgres data
rm -rf ./postgres/*

# Restart postgres
docker compose up -d postgres

# Short wait to ensure db spins up totally
sleep 5

# Import schema
docker compose exec postgres sh -c '/usr/bin/psql --username ${POSTGRES_USER} --dbname "sonarr-main" -f /setup/sonarr-main.sql'
docker compose exec postgres sh -c '/usr/bin/psql --username ${POSTGRES_USER} --dbname "sonarr-log" -f /setup/sonarr-log.sql'

# Migrate Sqlite DB to Postgres
docker compose -f docker-compose.yml -f docker-compose.loader.yml up -d pgloader
docker compose -f docker-compose.yml -f docker-compose.loader.yml exec pgloader /bin/sh -c 'pgloader --with "quote identifiers" --with "data only" --with "prefetch rows = 1000" /sonarr-config/sonarr.db "postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres/sonarr-main"'
docker compose -f docker-compose.yml -f docker-compose.loader.yml exec pgloader /bin/sh -c 'pgloader --with "quote identifiers" --with "data only" --with "prefetch rows = 1000" /sonarr-config/logs.db "postgresql://${POSTGRES_USER}:${POSTGRES_PASSWORD}@postgres/sonarr-log"'
docker compose -f docker-compose.yml -f docker-compose.loader.yml down pgloader