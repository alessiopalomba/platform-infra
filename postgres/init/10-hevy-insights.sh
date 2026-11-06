#!/usr/bin/env bash
# Database and user for app-hevy-insights. Runs once, when the data volume is empty.
# The password is passed as a psql variable, so it is quoted by psql and never echoed.
set -euo pipefail

psql -v ON_ERROR_STOP=1 -v app_password="$HEVY_INSIGHTS_DB_PASSWORD" \
     --username "$POSTGRES_USER" --dbname postgres <<'SQL'
CREATE ROLE hevy_insights LOGIN PASSWORD :'app_password';
CREATE DATABASE hevy_insights OWNER hevy_insights;
REVOKE CONNECT ON DATABASE hevy_insights FROM PUBLIC;
GRANT CONNECT ON DATABASE hevy_insights TO hevy_insights;
SQL
