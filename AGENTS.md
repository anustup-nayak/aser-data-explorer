# ASER Data Explorer

Public site for ASER reading and arithmetic data, 2012 to 2024. The standard: a number quoted from this site must survive peer review.

## Check
- Quick, no database: `npx tsc --noEmit --incremental false && npm run lint && npm test`. This skips 14 of the 73 tests, the API and district ones.
- Complete, about two minutes: `npm run verify:full`. It builds a throwaway local PostgreSQL, seeds it, starts the site and runs all 73 tests. Run it before any pull request that touches data, API routes or dependencies.
- If nearly every test fails with `null !== 0`, `sqlite3` is not installed.
- For visible changes, also look at the page at 360px and desktop width.

## What the code does not tell you
- `.env.local` on Anustup's Mac points at the production database (Neon). `npm run db:pg:migrate` and `db:pg:seed` read that file, so they write to production. Run them only when he asks. `verify:full` never reads it.
- Vercel deploys `main` to production. Work on a branch and open a pull request. Anustup merges.
- Never change a published number, unit, page reference or comparability label without the source PDF page. Gaps stay gaps: do not fill, average or interpolate.
- `package.json` pins `postcss` and `sharp` under `overrides`. When Next.js is upgraded, raise these too, or `npm audit` in CI keeps failing on the old versions.

## Skills to load first
If your tool has them. Skip any that are missing.
- Any change: `code-desk`.
- Charts and rankings: `dataviz`. Layout: `unslop`. React code: `vercel:react-best-practices`.
