---
name: Gated production deploy
description: >-
  Use when deploying a Cloudflare/SST app to production with post-deploy
  production checks, automatic rollback, guarded nightly data refreshes, and AI
  spend caps.
---
# Gated production deploy
1. Pre: `pnpm typecheck && pnpm test && pnpm build`.
2. Record current version (`wrangler deployments list` / git SHA) for rollback.
3. Deploy: `sst deploy --stage production`.
4. Post-deploy gate: run a Playwright "prod" suite against the live URL — answer sanity, core flows, mobile interactions, layout/spacing, axe a11y.
5. On any failure: roll back (`wrangler rollback` or redeploy previous SHA), report failing check with screenshot.
6. Nightly data refresh (cron Worker or CI): fetch → validate → only publish if source fetch succeeded AND key counts didn't drop > ~15% vs last; otherwise keep old artifact and alert.
7. AI spend: hard monthly cap tracked in D1/KV per call; refuse/degrade when exceeded; admin page with usage.
8. Desktop/CLI apps: tag `vX.Y.Z` → GitHub Actions builds, signs, publishes release, bumps Homebrew tap.
