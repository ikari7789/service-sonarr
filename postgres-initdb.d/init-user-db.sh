#!/usr/bin/env bash
set -e

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<-EOSQL
	CREATE DATABASE "sonarr-log";
	GRANT ALL PRIVILEGES ON DATABASE "sonarr-log" TO sonarr;
EOSQL