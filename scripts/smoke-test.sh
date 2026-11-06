#!/usr/bin/env bash
# Checks that the running stack is healthy and that each project user can reach only its own database.
# Usage: scripts/smoke-test.sh   (needs `docker compose up -d --wait` first)
# Reads passwords from the environment, or from .env when present.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -f .env ]; then set -a; . ./.env; set +a; fi
: "${HEVY_INSIGHTS_DB_PASSWORD:?HEVY_INSIGHTS_DB_PASSWORD is not set}"

app_psql() {
  docker compose exec -T -e PGPASSWORD="$HEVY_INSIGHTS_DB_PASSWORD" postgres \
    psql -h localhost -U hevy_insights -tA -v ON_ERROR_STOP=1 "$@"
}

echo "hevy_insights can connect to its database"
test "$(app_psql -d hevy_insights -c 'select current_user')" = "hevy_insights"

echo "hevy_insights can create tables in its database"
app_psql -d hevy_insights -c 'create table smoke_check (id int); drop table smoke_check;' > /dev/null

echo "hevy_insights cannot connect to the postgres database"
if app_psql -d postgres -c 'select 1' > /dev/null 2>&1; then
  echo "FAIL: hevy_insights reached the postgres database" >&2
  exit 1
fi

echo "OK"
