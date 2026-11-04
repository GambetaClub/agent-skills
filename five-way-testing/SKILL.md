---
name: Five-way testing
description: >-
  Use before shipping or after a feature/bug fix to test a web product five ways
  - unit, Playwright e2e on production, expert self-review, synthetic persona
  think-aloud UX runs, and axe accessibility - turning every reported bug into a
  test.
---
# Five-way testing
1. Unit: pure domain functions (pricing, calculators) pinned to real-world cases (`vitest` / `cargo test`). One shared function across web, API, MCP.
2. E2E: Playwright specs against local (miniflare) and production URL. Projects for WebKit iPhone + Chromium Pixel; set locale, geolocation (or denied), large text.
3. Expert self-review: have the agent review the product as a domain expert; list issues by severity; fix the top N with server-side validation + tests.
4. Synthetic personas: define 3–4 personas (device, goal, constraints). Script tasks in e2e/ux.ts with DOM-based pass/fail. Capture a screenshot per step; the LLM writes think-aloud ONLY from that step's screenshot/DOM. Report tasks passed, ease score (marked simulated), findings → fix → rerun same script, before/after table. Never claim simulated people are users.
5. Accessibility: `@axe-core/playwright` across every page, both themes, phone + desktop; target 0 serious/critical (WCAG 2.2 AA); Lighthouse mobile.
6. Bug → test: every user-reported bug gets a regression test (e.g. "no walking route > 3 km") before fixing.
7. Real users after: small invited sessions per segment; synthetic runs remain on every change.
