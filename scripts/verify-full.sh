#!/usr/bin/env bash
# Every release check, including the API and district tests that `npm test` skips without a server.
# Uses a throwaway local PostgreSQL. It never reads .env.local, so it cannot reach production.
# Needs: Node 22, sqlite3, PostgreSQL server binaries (macOS: brew install postgresql@16).
set -euo pipefail
cd "$(dirname "$0")/.."

# Use whichever PostgreSQL version is installed; the newest found wins.
for dir in /usr/local/opt/postgresql*/bin /opt/homebrew/opt/postgresql*/bin /usr/lib/postgresql/*/bin; do
  if [ -x "$dir/initdb" ]; then export PATH="$dir:$PATH"; fi
done
for tool in sqlite3 initdb pg_ctl createdb; do
  command -v "$tool" >/dev/null || { echo "verify-full: '$tool' is not installed" >&2; exit 2; }
done

work="$(mktemp -d /tmp/aser-verify.XXXXXX)"
db_port="${ASER_VERIFY_DB_PORT:-55432}"
web_port="${ASER_VERIFY_WEB_PORT:-3100}"
server_pid=""

# PostgreSQL refuses to run as root, which is the user in cloud sessions.
pg() { if [ "$(id -u)" = 0 ]; then (cd /tmp && runuser -u postgres -- env PATH="$PATH" "$@"); else "$@"; fi; }
if [ "$(id -u)" = 0 ]; then chown postgres "$work"; fi

cleanup() {
  if [ -n "$server_pid" ]; then kill "$server_pid" 2>/dev/null || true; fi
  pg pg_ctl -D "$work/db" -m immediate stop >/dev/null 2>&1 || true
  rm -rf "$work"
}
trap cleanup EXIT

pg initdb -D "$work/db" -U aser --auth=trust >/dev/null
pg pg_ctl -D "$work/db" -l "$work/db.log" -w -o "-p $db_port -k $work -c listen_addresses=127.0.0.1" start >/dev/null
pg createdb -h 127.0.0.1 -p "$db_port" -U aser aser

# Set explicitly: variables already in the environment win over .env.local.
export DATABASE_URL="postgresql://aser@127.0.0.1:$db_port/aser"
export DATABASE_URL_UNPOOLED="$DATABASE_URL"
export NEXT_PUBLIC_SITE_URL="http://localhost:$web_port"

node scripts/postgres.mjs migrate
node scripts/postgres.mjs seed
node scripts/postgres.mjs verify

npx tsc --noEmit --incremental false
npm run lint
npm run build

node node_modules/next/dist/bin/next start -p "$web_port" >"$work.server.log" 2>&1 &
server_pid=$!
for _ in $(seq 60); do
  curl -fsS "http://localhost:$web_port/api/metadata" >/dev/null 2>&1 && break
  kill -0 "$server_pid" 2>/dev/null || { cat "$work.server.log" >&2; exit 1; }
  sleep 1
done
curl -fsS "http://localhost:$web_port/opengraph-image" -o /dev/null
ASER_TEST_ORIGIN="http://localhost:$web_port" node --test tests/production.test.mjs
rm -f "$work.server.log"
echo "verify-full: all checks passed"
