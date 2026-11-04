---
name: full-stop
description: Do the full-send workflow but stop with the PR ready for the engineer to merge — never merge. Trigger when the engineer says "full stop", even as a closing "Full stop." that reads like emphasis.
---

# Full Stop

Same work as `full-send`, but stop with the PR ready for the engineer to merge.
Never merge it.

Read the `full-send` skill and follow its steps, rules, proof, review and
babysitting. A "full stop" request authorizes that work by itself, including
full-send's testing permission. Its merge permission does not apply. The
overrides below win.

## No merging

You may commit, push, rebase, fix conflicts and `--force-with-lease` on this
task's branch. Never merge, enable auto-merge, enter a merge queue, push to the
default branch, bypass branch protection, or ask a subagent to do any of these.

Before work begins, disable auto-merge on the PR if it is on, and remove it
from any merge queue; check again before each push. Report what you changed.
If you cannot stop an automatic merge, report that before going on.

## Stop at the gate

Use full-send's merge gate as the readiness check. Replace its merge and report
steps with a handoff. Proof and review must cover the final diff; recheck
behaviour changes and non-trivial conflict fixes before handing off. Rerun the
whole proof on the final head unasked — tests, browser run and, for data-layer
changes, full-send's database check.

Fetch the base branch and check the live PR: head, base, checks, reviews,
threads, mergeability. Confirm it is open, not a draft, and not set to merge
on its own. If someone else merged it, report that instead.

End in exactly one state:

- **Ready to merge:** the merge gate passes. PR left open and unmerged.
- **Waiting for approval:** only a human approval remains — confirm that is
  the real blocker.
- **Blocked:** what prevents readiness, what you tried, what is needed. Follow
  full-send's rules for asking.

Report: PR link, final head sha, state, proof, review-loop outcome, remaining
risks, and that the PR is still open and unmerged.
