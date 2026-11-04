---
name: full-send
description: Take the current task end to end without supervision — change, proof, review loop, PR, babysit, merge. Trigger only when the engineer says "full send".
---

# Full Send

The engineer said "full send" because they are not watching this session. They want the
work finished end to end: from its current state to a merged PR. Updates and
the final message go unread until long after you stop.

If they did not clearly say "full send", do not assume this autonomy.

## What "full send" grants, for this task only

- **Merging this PR** once the merge gate passes. This is the explicit go-ahead
  their global rules require; it covers this one PR and nothing else.
- Committing and pushing this task's branch, and `--force-with-lease` on it
  after a rebase.
- Any test method Proof needs — running the app or a dev server, browser
  automation, screenshots — without asking first, even where a project file
  says to ask. Rules about *how* to test still apply (the right command,
  fixture, test policy).

It does not grant: production changes, deleting data, touching other branches
or PRs, changes outside the repo, or bypassing a harness permission prompt.

## Rules that still hold

- No Claude/Anthropic authorship line in any commit, PR text or comment.
- `gh auth status` before the first push or PR; switch to the account their
  global rules name for this repo's owner.
- Base branch is the repo's default branch, never a colleague's unmerged branch.
- One commit per concern. Run the repo's formatters and linters before committing.
- Before acting on a PR, check no other session is pushing to it.

## Steps

1. **Finish the change.** Smallest change that fixes the case that happened.
   On the default branch, create a branch first. Load the repo's domain skills
   for the area you touch.
2. **Prove it.** See "Proof". Always includes an `agent-browser` run of the
   feature or bug, as the user would hit it.
3. **Review.** Run the `review-loop` skill until it agrees or gets stuck. If it
   gets stuck, ask (see "Asking").
4. **File the PR.** Rebase onto the latest default branch. Use the repo's PR
   skill if it has one (e.g. `create-pr`), else `gh pr create`. Body opens with
   the problem in plain words, then the fix, then one line on how it was proved.
   Attach screenshots for visible changes (`upload-screenshot`).
5. **Babysit the PR.** Fix CI failures and real review findings; reply to and
   resolve each thread. Prove each fix before pushing it. A fix that changes
   behaviour gets one more `review-loop` round.
6. **Merge** when the merge gate passes.
7. **Report:** PR link, merge commit, proof, and every decision you made for them.

Stay active from step 1 to step 7. If you end your turn while checks or bots
are pending, the work stops — nobody will prompt you again. Wait with a
background watcher that wakes you: `gh pr checks <n> --watch` with
`run_in_background`, or `Monitor` with an until-loop on the PR's state. Never
poll in a foreground sleep.

## Proof

Evidence you observed yourself in this session — command output, a
reproduction, a screenshot. Use the most direct one the change allows:

- Reproduce the original failure, apply the fix, watch the same reproduction pass.
- Run the checks CI runs for the touched areas (lint, typecheck, tests).
- Backend behaviour with no covering test: one endpoint test that fails without
  the fix (client → status → payload). Never a frontend test.
- Required on every full send: load the `agent-browser` skill, run the app,
  and drive the feature or the bug's reproduction steps in a real browser.
  For a bug, reproduce it before the fix and see it gone after. Save a
  screenshot of the result and attach it to the PR. If the change has no
  browser surface (pure backend, CI, docs), drive the closest page that uses
  it, or say in the PR why there is none. Green mocked tests do not prove the
  user experience works.
- Required when the change touches the data layer (models, migrations,
  backfills, tasks or endpoints that write rows): after the browser run, query
  the local database and check every row the run created, changed or deleted —
  right tables, links between them, statuses, no orphans, nothing extra. Same
  after any backfill or data migration: run it locally and count what it
  touched. Put the queries' key rows in the proof.
- Run the whole proof again on the final head after every change, without
  being asked: tests, browser run and database check.

If something renders wrong or a hook fails in a file you did not touch, rule
out the environment first (stale build, missing images, expired SSO, second dev
server) and say how.

No way to prove a change means no full confidence: ask.

## Merge gate

All true on the latest commit:

- Proof covers every change in the diff, including the `agent-browser` run
  and, for data-layer changes, the database check.
- Required checks are green.
- Review bots have finished; each finding is fixed or dismissed with a written reason.
- Every review thread is resolved.
- No human review requests changes.
- The branch is up to date with the default branch and GitHub reports it mergeable.

Merge with the method the repo uses (check allowed methods and recent merged
PRs). With a merge queue or auto-merge, stay until GitHub reports it merged.
Never `--admin` or any branch-protection bypass.

## Asking

A question in a normal message goes unseen and the session looks done. Ask with
`AskUserQuestion`, with all context in the question: the PR link, what blocks
you, the options with your recommendation first.

Ask only when you cannot continue alone:

- You cannot prove the change.
- The merge gate cannot pass and you cannot fix it.
- The next step is outside the grant above.
- The goal is ambiguous in a way that changes the result.
- Another PR makes this one obsolete.

Decide everything else with sensible defaults and list those decisions in the
report. If the question gets no answer, take the safe path: leave the PR open
and unmerged, and start the final message with the question.
