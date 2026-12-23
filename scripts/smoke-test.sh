#!/usr/bin/env bash
# Checks that the running stack is healthy and that each project user can reach only its own database.
# Usage: scripts/smoke-test.sh   (needs `docker compose up -d --wait` first)
# Reads passwords from the environment, or from .env when present.
set -euo pipefail
cd "$(dirname "$0")/.."

if [ -f .env ]; then set -a; . ./.env; set +a; fi
: "${GHISA_DB_PASSWORD:?GHISA_DB_PASSWORD is not set}"

app_psql() {
  docker compose exec -T -e PGPASSWORD="$GHISA_DB_PASSWORD" postgres \
    psql -h localhost -U ghisa -tA -v ON_ERROR_STOP=1 "$@"
}

echo "ghisa can connect to its database"
test "$(app_psql -d ghisa -c 'select current_user')" = "ghisa"

echo "ghisa can create tables in its database"
app_psql -d ghisa -c 'create table smoke_check (id int); drop table smoke_check;' > /dev/null

echo "ghisa cannot connect to the postgres database"
if app_psql -d postgres -c 'select 1' > /dev/null 2>&1; then
  echo "FAIL: ghisa reached the postgres database" >&2
  exit 1
fi

echo "OK"
