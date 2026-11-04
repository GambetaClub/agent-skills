#!/usr/bin/env bash
# Lists every worktree with its safety verdict. --remove actually deletes the safe ones.
set -u
REMOVE=0; [ "${1:-}" = "--remove" ] && REMOVE=1
cd "$(git rev-parse --show-toplevel)" || exit 1
main=$(git worktree list --porcelain | grep -m1 '^worktree ' | cut -d' ' -f2-)
git worktree list --porcelain | grep '^worktree ' | cut -d' ' -f2- | while read -r wt; do
  [ "$wt" = "$main" ] && { echo "KEEP   $wt (main checkout)"; continue; }
  br=$(git -C "$wt" symbolic-ref --quiet --short HEAD)
  dirty=$(git -C "$wt" status --porcelain | wc -l | tr -d ' ')
  if [ "$dirty" != "0" ]; then echo "KEEP   $wt [$br] ($dirty uncommitted)"; continue; fi
  if [ -n "$br" ]; then
    up=$(git -C "$wt" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)
    if [ -z "$up" ]; then echo "KEEP   $wt [$br] (no upstream)"; continue; fi
    ahead=$(git -C "$wt" rev-list --count "$up"..HEAD)
    [ "$ahead" != "0" ] && { echo "KEEP   $wt [$br] ($ahead unpushed)"; continue; }
  else
    git branch -r --contains "$(git -C "$wt" rev-parse HEAD)" | grep -q . \
      || { echo "KEEP   $wt (detached, commit not on any remote)"; continue; }
  fi
  if [ "$REMOVE" = "1" ]; then git worktree remove "$wt" && echo "REMOVED $wt"
  else echo "SAFE   $wt [${br:-detached}]"; fi
done
[ "$REMOVE" = "1" ] && git worktree prune
exit 0
