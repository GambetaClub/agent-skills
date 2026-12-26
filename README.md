<p align="center"><img src=".github/icon.svg" width="96" height="96" alt="agent-skills icon"></p>

<div align="center">

# agent-skills

**Claude Code skills that take a task from idea to merged pull request.**

<p><a href="#install"><img src="https://img.shields.io/badge/install-copy_a_folder-2b6cb0" alt="Install by copying a folder"></a></p>

<p>
  <a href="#how-it-works">How it works</a> ·
  <a href="#skills">Skills</a> ·
  <a href="#install">Install</a> ·
  <a href="#privacy">Privacy</a>
</p>

</div>

Claude Code skills for autonomous task runs, parallel PRs, PR walkthroughs, pair-programming, product planning and storytelling.

## How it works

1. Copy the folder of a skill you want into `~/.claude/skills/`.
2. Restart Claude Code.
3. Ask for the skill by name, or say its trigger phrase (for example "full send").

## Skills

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

## Install

```sh
git clone https://github.com/GambetaClub/agent-skills
mkdir -p ~/.claude/skills
cp -R agent-skills/review-loop ~/.claude/skills/
```

`<your-gh-username>` in `parallel-prs` is a placeholder for your GitHub login. Several skills assume the GitHub CLI (`gh`) and `~/.claude/` paths.

## Privacy

A skill is a text file of instructions, two of them with a shell script. Read it before you install it: your agent will follow it with your tools and accounts.
