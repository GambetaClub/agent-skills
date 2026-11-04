#!/usr/bin/env bash
# Opens the current repo's local Postgres in db-studio and prints the link.
set -euo pipefail
studio=~/Code/personal/tools/db-studio/db-studio
root=$(git rev-parse --show-toplevel)

url=$(grep -hsE '^DATABASE_URL=postgres' "$root"/.env "$root"/*/.env | head -1 | cut -d= -f2- | tr -d '"'"'" || true)
if [[ -z "$url" ]]; then
  compose=$(find "$root" -maxdepth 2 -name 'docker-compose*.y*ml' -not -path '*/node_modules/*' | head -1)
  [[ -n "$compose" ]] || { echo "no DATABASE_URL in .env and no docker-compose file in $root" >&2; exit 1; }
  val() { grep -hoE "$1[=:] *[^ \"']+" "$compose" | head -1 | sed -E "s/$1[=:] *//"; }
  user=$(val POSTGRES_USER); pass=$(val POSTGRES_PASSWORD); db=$(val POSTGRES_DB)
  port=$(grep -hoE '"?[0-9]+:5432"?' "$compose" | head -1 | tr -d '"' | cut -d: -f1)
  url="postgres://${user:-postgres}:${pass:-postgres}@localhost:${port:-5432}/${db:-${user:-postgres}}"
fi

host=$(sed -E 's#^[^@]*@([^:/]+).*#\1#' <<<"$url")
[[ "$host" =~ ^(localhost|127\.0\.0\.1|db|postgres)$ ]] || { echo "refusing non-local database host: $host" >&2; exit 1; }
url=$(sed -E 's#@(db|postgres)([:/])#@localhost\2#' <<<"$url")

for p in 4983 4984; do lsof -ti tcp:$p -sTCP:LISTEN | xargs kill 2>/dev/null || true; done
log=$(mktemp -t db-studio)
nohup "$studio" "$url" >"$log" 2>&1 &
for _ in $(seq 1 30); do
  curl -sf -o /dev/null http://localhost:4984/ && lsof -ti tcp:4983 -sTCP:LISTEN >/dev/null && break
  sleep 1
done
curl -sf -o /dev/null http://localhost:4984/ || { echo "db-studio did not start; log: $log" >&2; tail -20 "$log" >&2; exit 1; }
echo "repo: $root"
echo "db:   $(sed -E 's#://([^:]+):[^@]*@#://\1:***@#' <<<"$url")"
echo "open: http://localhost:4984"
