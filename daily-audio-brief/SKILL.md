---
name: Daily audio brief
description: >-
  Use when setting up an automated personal morning brief - scheduled job
  gathers data, LLM curates and writes a spoken script, TTS renders MP3,
  delivered by email and private podcast RSS.
---
# Daily audio brief
1. Scheduler: Cloudflare Worker cron (`0 4 * * *` UTC ≈ 06:00 CEST), launchd, or GitHub Actions cron.
2. Gather: weather (Open-Meteo), RSS news, `gh` issues + yesterday's commits, calendar, notes (Obsidian daily note), market watchlist.
3. Curate: cheap model (Haiku-class via OpenRouter) picks 3–5 items relevant to a profile file of interests, one-line "why it matters".
4. Script: writer model, locked persona/style prompt, ~250–500 words, speak IDs naturally, closing one-liner.
5. TTS: ElevenLabs (fixed voice) → MP3.
6. Deliver: upload to R2; Worker serves RSS at a token-gated URL (long random token); subscribe in Apple Podcasts. Email version via React Email + Resend.
7. Cost check (~cents/day); keep keys in Worker secrets. Package as an agent skill ("good morning") for on-demand runs.
