#!/usr/bin/env bash
# Cloud sessions start without sqlite3 or node_modules, and the tests need both. Does nothing on a Mac.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "$CLAUDE_PROJECT_DIR" || exit 0
if ! command -v sqlite3 >/dev/null; then
  { apt-get update && apt-get install -y sqlite3; } >/tmp/aser-setup.log 2>&1 \
    || echo "sqlite3 could not be installed, so npm test will fail. See /tmp/aser-setup.log"
fi
[ -d node_modules ] || npm ci >>/tmp/aser-setup.log 2>&1 || echo "npm ci failed. See /tmp/aser-setup.log"
exit 0
