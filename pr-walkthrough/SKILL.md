---
name: pr-walkthrough
description: Walk the engineer through what a PR does, with code references, and open the diff in hunk in a cmux side split with numbered notes on the key lines, then answer their hunk comments in hunk. Use when asked "what does PR #N do", "explain this PR", "walk me through the PR", "which parts should I review", "how does this mechanism work", or "show me what you did".
---

# PR walkthrough

Goal: The engineer understands the PR in 2 minutes, can click through the code, and
knows how to test it — without asking the usual follow-ups (why, what was there
before, how do I test it, what does this word mean).

If they say "just explain" or "from the beginning", skip hunk: give the context
first (what the system is, what existed), then the PR, in the terminal.

## 1. Read the PR

```bash
gh pr view <N> --json title,body,headRefName,baseRefName,files,additions,deletions
git fetch -q origin <base> <head>
git diff origin/<base>...origin/<head> -- <the files that matter>
```

- Base is the PR's `baseRefName` (usually `develop`). Use three dots.
- Skip lockfiles, generated code and pure renames when reading.
- Rank files by "would the PR still work without this?" Core first.
- Note: does existing data need a backfill; must another PR merge first (name it);
  is there a linked PR in another repo (walk both in one pass).
- Check every claim against the code before you make it. A wrong "this function
  is read-only" costs them more than the walkthrough saves.

Offer (don't do unasked) to switch their main checkout to the branch and run
`make dev`, so they can use it before reading it.

## 2. Notes first: open hunk and annotate

Show whole functions, not 3-line hunks: a bare diff is hard to follow without
the code around it. `git diff -W` expands each change to its enclosing function;
hunk reviews the patch.

```bash
printf '%s\n' <core file> <second file> '*' > <scratchpad>/order.txt   # story order
git diff --no-ext-diff --find-renames -W -O<scratchpad>/order.txt \
  origin/<base>...origin/<head> > <scratchpad>/pr<N>-W.patch
cmux new-split right --focus false --command \
  "cd <repo> && hunk patch <scratchpad>/pr<N>-W.patch --agent-notes"
sleep 3 && command hunk session list   # note the session id; a patch session has no repo
```

Never run `hunk diff`/`hunk patch` in the Bash tool itself: they are interactive TUIs.

Code the PR depends on but does not change (a caller, the model, the registry)
never shows in the diff. Point at it from a note with its absolute `path:line`
and one line on why it matters.

Find new-side line numbers with `git show origin/<head>:<file> | grep -n '<pattern>'`,
write the batch to the scratchpad, then:

```bash
command hunk session comment apply <session-id> --stdin --focus < notes.json
```

```json
{"comments":[
  {"filePath":"path/from/repo/root.py","newLine":42,
   "summary":"1/6 The big idea: ...","rationale":"Before X. Now Y. Why."}
]}
```

- The notes carry the explanation. 5-10 of them, numbered `1/N` top to bottom in
  the order hunk shows them (files by `order.txt`, then by line), so stepping
  through notes reads as the story. Tell the story in that order, not the reverse.
- `summary` = one short line. `rationale` = before / now / why; for non-trivial
  logic, 3-6 lines of plain pseudo code instead.
- Extra items: `Bonus:` or `Side fix:` without a number.
- `filePath` is repo-relative (hunk needs it); terminal paths are absolute.
- `hunk session navigate <session-id> --file <f> --new-line <n>` jumps their view.

## 3. Answer their hunk comments in hunk

Their saved notes are appended to `~/.cache/hunk/notes.jsonl` by the
`~/.config/hunk/extensions/notify-claude.ts` extension. Wait on it in the
background, event-driven, no polling. `tail | head -1` never exits (tail holds
the pipe), so read one line and kill tail:

```bash
F=~/.cache/hunk/notes.jsonl
tail -n0 -F "$F" | { IFS= read -r line; echo "$line"; pkill -f "tail -n0 -F $F"; }
``` On each note: reply on the same line with `hunk session comment add`,
make a requested change if it is in scope, then wait again. Never answer a hunk
comment only in the terminal.

## 4. Terminal: a short index, not a second copy

Follow the reply-style rules in your `CLAUDE.md`: about 150 words, backticks on
every path or symbol, one bold line for the must-do.

1. **The problem in plain words and what the code did before.**
2. What the PR does, and the type: bug fix / behaviour change / refactor / new
   feature, and whether it changes anything versus develop.
3. **Terms**: one plain sentence for each domain or code concept the PR
   introduces, before using it.
4. **Key parts**, max 5, each an absolute `path:line` on its own line plus the
   note number that explains it.
5. **Cases** when behaviour branches on state (mode, type, existing data): a small
   table (A→B, B→A, A→A, old data). More than 4 rows → offer an artifact
   (`artifact-house-style`). If models change, say which rows are created or changed.
6. **Test it**: branch to run, tenant + project (find a real one locally or on
   dev), the clicks, what they should see, which DB rows to check. One screenshot
   for a visible change.
7. **Risks**, max 3. **Side findings** separately, never blocking, each labelled
   "already on develop" or "added by this PR".
8. End with one testable action (e.g. "press `n` in hunk to jump to note 1"). No menu.

"Worth learning" only when they ask to learn something.

Point at the branch's line numbers, and say so if the local checkout is on another
branch.
