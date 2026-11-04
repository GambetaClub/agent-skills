---
name: parallel-prs
description: Fan out several problems or GitHub issues into parallel PRs — up to 5 implementer agents and 5 reviewer agents at once (Opus 5.5, medium effort), each PR reviewed + fixed + commented by a fresh agent, then run through /review-triage. Runs on a self-paced /loop until the queue is empty. Use when the engineer says "parallel PRs", "fan these out", "work these issues in parallel", "solve all of these at once", "spin up agents for these", or passes a list of issues/problems to /parallel-prs.
---

# Parallel PRs

The engineer hands over N tasks. This session is the **orchestrator**: it never writes code.
It keeps a queue, spawns agents, checks their output, and reports.

## Hard rules

- Implementers: `Agent(subagent_type: "pr-implementer", isolation: "worktree")`.
- Reviewers: `Agent(subagent_type: "pr-reviewer", isolation: "worktree")`.
- Both agent files pin `model: claude-opus-5-5` + `effort: medium`. **Do not pass `model`** on these calls — it would override the pin. This overrides the global "Opus 5 low effort" subagent rule, for this skill only.
- **Max 5 implementers + 5 reviewers running at once.** Count before every spawn.
- A review that makes fixes pushes them to the PR's own branch before it reports done. Nothing stays only in a worktree.
- Nothing in git or GitHub is Claude-attributed. The rule is in both agent files; you still verify (step 4).
- Never merge. Never touch a PR that is not in the queue.

## Start

1. Parse the input into tasks. Each task gets a **mode** (default `full`):

   | Mode | What runs |
   |------|-----------|
   | `full` | implement → PR → review → triage |
   | `no-review` | implement → PR → triage |
   | `review` | existing PR #N → review → triage |
   | `investigate` | one implementer told "report only, no code, no PR" |

   the engineer may also say: a base branch (default `develop`), "skip triage", or a mode per task. Anything ambiguous about *what* a task means → ask once, up front, for all tasks together.
2. Preflight: `gh auth status` (must be `<your-gh-username>`, else `gh auth switch --user <your-gh-username>`), `git fetch origin`.
3. Write the queue to `~/.claude/parallel-prs/<YYYY-MM-DD-HHMM>.json` — one entry per task:
   `{id, task, mode, branch, status, pr, implementer, reviewer, notes}`.
   `status`: `queued → implementing → pr-open → reviewing → triaged | done | failed`.
   Branch name: `feat/<issue>-<slug>` or `fix/<slug>` — pick from the task.
4. Spawn the first wave (step "Tick") in **one message** so they run in parallel.
5. Start the loop: `Skill(loop, args: "/parallel-prs tick <queue file>")` — self-paced. Agent completions wake you anyway; the loop is the fallback (`ScheduleWakeup` 1200s).

## Tick (every wake-up, and whenever an agent finishes)

1. Re-read the queue file. It is the source of truth, not your memory.
2. For each agent that finished since last tick:
   - **Implementer** → record the PR URL. `mode=full` → `pr-open`. `no-review` → triage now. `investigate` → `done`, keep its report for the summary. No PR → `failed` + reason.
   - **Reviewer** → first confirm its fixes are on GitHub: its worktree is clean and local `HEAD` equals `git ls-remote origin <PR head branch>`. Anything uncommitted or unpushed: commit it and push to that PR branch yourself (`pull --rebase` first if rejected), never leave it in the worktree. Then `Skill(review-triage, args: "#<N>")` (unless "skip triage") → `triaged`.
3. **Attribution check** on every PR that changed this tick:
   ```bash
   gh pr view <N> --json body,commits,comments \
     | grep -iE 'co-authored-by: claude|claude-session|generated with \[?claude|anthropic'
   ```
   Any hit: fix it yourself (edit the body/comment, or amend + force-push that PR's branch), then say you did.
4. Fill free slots, all spawns in one message:
   - Reviewer slots (`reviewing` < 5): oldest `pr-open` first.
   - Implementer slots (`implementing` < 5): oldest `queued` first.
5. Report in this shape, nothing more:
   ```
   Queue: 3 done · 5 implementing · 2 reviewing · 4 queued
   New: #6012 opened (issue #5980) · #6007 reviewed, 2 fixes, triaged human-required
   Needs you: #6007 — <one line>
   ```
6. All tasks `triaged`/`done`/`failed` → final summary, then `ScheduleWakeup(stop: true)`.

## What each agent prompt must contain

**Implementer:** the task text (or issue number + repo), base branch, branch name, mode. For `investigate`: "report only — no edits, no PR".

**Reviewer:** PR number and the original task text. **Nothing else** — not the implementer's report or "Skipped / unsure" line, not your own suspicions. A reviewer's value is the places nobody pointed it at. Keep the implementer's "Skipped / unsure" for the final summary.

Keep prompts short — the agent files already carry the process and the authorship rule.

## Changes after a review

A reviewer is never reused to build something. Changes after a review (the engineer's decisions, or your own call on a "Needs engineer" item) go to the PR's **original implementer** (`SendMessage` — it keeps its context), then a **new** reviewer looks at the new commits. A PR is `triaged` only when its latest commit was reviewed by an agent that did not write it.

Not agent teams: teammates can't get their own worktree, and direct implementer↔reviewer messaging gives the reviewer the implementer's context — the opposite of what review is for.

## Final summary

One table: task · PR · review outcome · triage label · needs-engineer. Then list PRs with a
user-visible UI change — they still need a demo (`create-pr` step 7), which is not run in
parallel because `run-branch` swaps the single local stack.

## Failure handling

- Agent crashed or returned no PR → `failed` with the reason. Do not retry automatically; list it in "Needs you".
- A hook fails in a file the diff never touched → environment (see `local-checks` skill). Say so; do not let agents `--no-verify`.
- Two tasks turn out to touch the same files → finish the first, then rebase the second's branch before its review.
