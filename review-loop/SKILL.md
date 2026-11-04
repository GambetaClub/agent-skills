---
name: review-loop
description: Review the current change in a loop with fresh Claude reviewer subagents, fixing real findings with the smallest change, before (or after) filing a PR. Use when the engineer says "review loop", "review-loop", "loop a reviewer on this", or when full-send / full-stop reach their review step.
---

# review-loop

Make the change more correct by having a fresh Opus reviewer read the diff,
answering its findings, and repeating. Make the smallest changes that satisfy
real findings. Watch for scope creep and push back when a finding is wrong.

## Budget

- Default: 3 rounds. Round 1 reviews the whole change. Later rounds review only
  code changed since the last round plus open findings.
- Extend to 5 only for security, permissions, tenant isolation, data loss, or
  state/concurrency, while a blocker or should stays open with evidence. Or when
  the engineer asks.
- Stop early when a round returns only nits. Declined nits and comment-, doc- or
  format-only fixes need no new round.
- One reviewer per round. The reviewer must not start subagents.
- Keep a ledger: id, severity, outcome (fixed / disagreed / declined), evidence.

## 1. Scope

Run `git status --short`. Never stash, discard or include unrelated changes.
Limit the review to the change's paths if they separate cleanly; otherwise stop
and ask.

Find the base after `git fetch origin`:

- Open PR: `gh pr view <n> --json baseRefName,headRefOid`. Confirm `HEAD` is
  the PR head, or ahead only by this change. Base:
  `git merge-base HEAD origin/<baseRefName>`.
- No PR: `git merge-base HEAD origin/<default-branch>`. Confirm the base is the
  default branch, never a colleague's unmerged branch.

The change is base → working tree on those paths, untracked files included.
Use one diff command for every round. Write intent and out-of-scope in 1–2
sentences. Run the checks that cover the change (the repo's lint, typecheck and
tests for touched areas). Never send code the change breaks. Note missing or
already-failing checks in the brief.

## 2. Start the reviewer

Each round is a **new** `Agent` call — never `SendMessage` to a previous
reviewer, so no reviewer anchors on its own earlier verdict.

- `model: "opus"`, `effort: "medium"`. This overrides the global "low effort"
  subagent rule for review-loop only.
- `subagent_type`: `code-review` if listed (read-only tools), else
  `general-purpose`.
- Give it only the brief below: the diff, the intent, the checks. Not your
  reasoning, not your conclusions, not the conversation.

Do not edit the scoped files while it runs. Wait for its notification; do not
poll or start a second reviewer. A timeout, error or empty reply is not an
approval — restart the round once, then report the blocker.

Round 1 brief:

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path>  Base: <sha>
Intent: <intent>  Out of scope: <scope>  Checks: <results>
See: git diff <base> [-- <paths>]; git status --short (read untracked files).
Read the surrounding code and every caller of what changed. Find bugs, broken
callers, and mismatch with the intent. Skip style unless it hides a bug.
Hold the change to its smallest form: flag code, tests, comments or guards the
intent does not need. Other paths, rare cases, small perf, extra compat: nits.
blocker = the intended case is wrong. should = a real bug callers will hit, within intent. nit = the rest.
Reply exactly:
VERDICT: APPROVE or CHANGES
R1 [blocker|should|nit] <file>:<line> <claim>. Fix: <suggestion>   (stable ids)
```

## 3. Answer findings

Check every finding and its severity yourself; a reviewer's label is a claim.
Another path, a rare case or a small cost is a nit whatever it was labelled.

- **Agree:** smallest fix. Prefer delete or narrow over a new lock, cache,
  helper or option. Add a test only when the engineer's test rules say it earns its
  place (backend endpoint behaviour; never frontend).
- **Disagree:** say why with evidence — `file:line`, test output, command output.
- **Nit or out of scope:** decline in one line and list it as a follow-up.

Update the ledger. Re-run the checks and `git diff --shortstat <base>`. If the
review grew the diff, cut first. Never agree just to end the loop.

## 4. Next round

Start one only if budget remains and a blocker or should is open, or behaviour
code changed since the last approval. New `Agent`, same model and brief, plus:

- the ledger (`fixed:` / `disagree:` / `declined:` with evidence),
- the change since last round (`git diff <last-round-sha>` or the files touched).

Tell it: review open ids and changed code only; mark each old id `resolved` or
`still open: <reason>`.

## 5. Stop

- **Agreed:** APPROVE on the current behaviour diff, no blocker or should open,
  no concern of your own.
- **Stuck:** an item stays disputed after two replies, or the budget ends. Show
  both sides in 2–3 lines each; the engineer decides. Budget end is not approval.

Do not push during the loop. After agreement, commit and push only if the
calling skill or the engineer's standing rules allow it.

Report: rounds, what the reviewers changed, diff size before/after, fixed and
declined findings with reasons, pushed or not.
