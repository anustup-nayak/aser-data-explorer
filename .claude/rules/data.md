---
paths:
  - "drizzle/**"
  - "db/**"
  - "scripts/postgres.mjs"
  - "app/lib/datasets.ts"
---
# Data changes
- Do not edit a migration that is already on `main`. Add the next numbered file and its entry in `drizzle/meta/_journal.json`.
- Every new value needs its official source URL, PDF page, unit, construct and comparability designation.
- State figures are single-grade; district figures are 2024 grade-band estimates. Never put them in one series.
- Finish with `npm run verify:full`, and report the row count and checksum it prints.
