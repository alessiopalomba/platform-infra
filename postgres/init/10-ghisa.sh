#!/usr/bin/env bash
# Database and user for app-ghisa. Runs once, when the data volume is empty.
# The password is passed as a psql variable, so it is quoted by psql and never echoed.
set -euo pipefail

psql -v ON_ERROR_STOP=1 -v app_password="$GHISA_DB_PASSWORD" \
     --username "$POSTGRES_USER" --dbname postgres <<'SQL'
CREATE ROLE ghisa LOGIN PASSWORD :'app_password';
CREATE DATABASE ghisa OWNER ghisa;
REVOKE CONNECT ON DATABASE ghisa FROM PUBLIC;
GRANT CONNECT ON DATABASE ghisa TO ghisa;
SQL
