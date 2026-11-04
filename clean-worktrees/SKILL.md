---
name: clean-worktrees
description: Remove git worktrees whose work is fully committed and pushed, then switch the main checkout to develop. Use when the engineer says "clean my worktrees", "remove worktrees", "prune worktrees", "back to develop", or similar.
---

# Clean worktrees

1. Dry run first, always:

   ```bash
   ~/.claude/skills/clean-worktrees/clean-worktrees.sh
   ```

   `SAFE` = clean tree, upstream set, 0 unpushed commits (or a detached HEAD whose
   commit is on a remote branch). Everything else prints `KEEP` with the reason.

2. Show the engineer the `SAFE` list and the `KEEP` reasons. Then remove:

   ```bash
   ~/.claude/skills/clean-worktrees/clean-worktrees.sh --remove
   ```

3. Switch the main checkout to develop (only if it is clean):

   ```bash
   git -C <main-checkout> checkout develop
   ```

Never delete branches — only worktrees. Never touch a worktree another session may be using.
