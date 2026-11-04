# agent-skills

Claude Code skills for autonomous task runs, parallel PRs, PR walkthroughs, pair-programming, product planning and storytelling. Drop a folder into `~/.claude/skills/` and restart Claude Code.

| Skill | What it does |
|---|---|
| `full-send` | Takes a task end to end without supervision: change, proof, review loop, PR, babysit, merge |
| `full-stop` | Same as `full-send`, but stops with the PR ready for you to merge |
| `parallel-prs` | Fans out several tasks or issues into parallel PRs, each reviewed by a fresh agent |
| `review-loop` | Reviews the current change in a loop with fresh reviewer subagents and fixes real findings |
| `pr-walkthrough` | Walks you through a PR with code references and numbered notes in a diff viewer |
| `shotgun` | Pair-programming mode: you type the code, the agent plans, points and reviews |
| `clean-worktrees` | Removes fully pushed git worktrees and returns the main checkout to the base branch |
| `db-studio` | Opens the local database of the repo you are in, in the browser |
| `five-way-testing` | Tests a change from five angles |
| `gated-production-deploy` | Production deploys behind explicit gates |
| `product-idea-to-plan` | Turns a rough product idea into a plan |
| `launch-and-storytelling` | Launch and storytelling guidance |
| `agent-lab` | One subagent per version to compare several UI variants side by side |
| `daily-audio-brief` | Spoken daily brief |

`<your-gh-username>` in `parallel-prs` is a placeholder for your GitHub login. Several skills assume the GitHub CLI (`gh`) and `~/.claude/` paths.
