#!/usr/bin/env bash
# Before Claude finishes: if code changed, types and lint must pass. Exit code 2 sends Claude back to fix it.
cd "$CLAUDE_PROJECT_DIR" || exit 0
[ -d node_modules ] || exit 0
[ -n "$(git status --porcelain -- app db scripts tests '*.ts' '*.mjs' package.json)" ] || exit 0
{ npx tsc --noEmit --incremental false && npm run --silent lint; } 1>&2 || exit 2
