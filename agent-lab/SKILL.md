---
name: agent-lab
description: Orchestrate one subagent per version to build 5 (then 10) different storytelling/interactive versions of a UI section, plus a "Still" baseline, published side by side on a /lab/<section> page so the user picks. Commit and push per section. Use when the user says "agent lab", "make versions with agents", "5 versions of this section", "propose different solutions on the lab page", or asks for multiple alternatives of a section built by agents.
---

# Agent lab

You are the orchestrator, not the builder. One agent builds one version. You make the lab page, review the result, fix small issues and commit. The user picks the version they want.

## Rules

- **One agent per version**, all spawned at once in one message.
- **You pick the model and effort per agent.** Default: `model: "opus"` and "Medium effort" in the prompt. Change it only with a reason:
  - Higher effort for a hard story: complex geometry, many pinned steps, an SVG drawn by hand.
  - Low effort for simple jobs: the Still version, small fixes sent back, cleanup.
  - Opus for anything that writes UI. Never let an agent inherit the parent model.
- **5 versions first** (A–E) plus **F "Still"**: no animation, the clearest static layout. It is the baseline every animated version must beat.
- **Round 2 only when asked**: 5 more (G–K), each a new idea, not a tweak of round 1.
- **Motion must earn its place.** An animation must show an order, a cause and its effect, a change or a comparison better than the still version does. Otherwise the agent cuts it.
- **Scroll-driven by default.** No click required to see the story. Hover or drag may add delight but is never needed.
- **Text swaps**: a small blur cross-fade (2–4px blur, 6–12px y, about 400ms, no overshoot). Never pop-in.
- **Desktop and phone both designed on purpose.** Pinned scenes leave room for the fixed navbar (measure it) and fit 360x640 up to 1920x1080, with no sideways scroll.
- **Never submit real forms** while testing (email, payments). Say so in the brief.

## Steps

1. **Read the section** and the project rules (AGENTS.md, design tokens, one approved section as the quality bar).
2. **Write two files in the scratchpad**:
   - `lab-brief.md`: shared rules for every agent (template below).
   - `<section>-copy.md`: the facts, copy, photos and data the agents may use. Nothing invented.
3. **Scaffold** before spawning, so agents only write their own file:
   - Stubs `app/_components/lab/<section>/<Section><Name>.tsx`, each with a unique root id.
   - `app/lab/<section>/page.tsx`: a sticky black label bar per version ("A · Orbit"), then Current, then A–F. Add the warning "do not submit" on form labs.
4. **Spawn 5 agents** (and one for Still, or write Still yourself). Each prompt has: the brief path, the copy path, its file path, component name, root id, letter, a one-line story idea that differs from the others, and the lab URL.
5. **Say which model and effort** each agent got, in one line, when you report the spawn.
6. **Review each version yourself** when it finishes:
   - `tsc` and lint pass.
   - Screenshots at 1440x900, 768x1024, 390x844 and 360x640, at several scroll points.
   - No sideways scroll (`scrollWidth > innerWidth`), no hydration or console errors, nothing under the navbar.
   - Run the checklist from `better-ui`, `better-layout` and `make-interfaces-feel-better`.
   - Send real problems back to that agent with `SendMessage`. Fix one-line issues yourself.
7. **Remove stray files** that agents left in the repo (screenshots and the like).
8. **Commit and push that section**: one commit per section. Check `gh auth status` first. Then move to the next section.
9. **Report** the lab URLs and wait for the user's picks.
10. **After the picks**: wire the chosen version into the real page, delete the lab page and the variant folder, verify, commit.

## Brief template (`lab-brief.md`)

```
# Lab brief: one alternative version of <section>
Repo, branch, product goal (what the visitor should do). Look: <style words>; little text; storytelling + interactive, scroll-driven, no clicks required.
Read first: AGENTS.md, the current section (keep its copy unless told otherwise), <approved section> as the quality bar, the design tokens.
Stack: <framework, motion lib, ui kit>. No new dependencies.

## Motion must earn its place
Every animation must tell the story better than the same content without it. If a still version says it just as clearly, simplify.

## Must-haves
- Desktop and phone both designed on purpose; pinned scenes clear the <N>px navbar; fit 360x640 → 1920x1080; no sideways scroll.
- Readable: body ≥16px weight 400, labels ≥14px, balanced headings, pretty paragraphs, curly quotes.
- Text swaps: small blur cross-fade, no pop-in.
- Hover only on hover-capable pointers; name the transition properties; press scale 0.96; reduced motion gives a clear static story.
- Accessible: semantic headings, real buttons, alt text.
- Apply better-ui, better-layout and make-interfaces-feel-better as a checklist on your own work.

## Rules
- Write ONLY your one file. Root element with the given id. No tests. No git write commands.
- Git rule (verbatim): NEVER add `Co-Authored-By: Claude`, `Claude-Session:`, "Generated with Claude Code", or any Claude/Anthropic authorship line to ANY text you write into git or GitHub.
- Never submit real forms. Screenshots go only in <scratchpad>/<your-name>/.

## Verify
tsc + lint pass. Do not start another dev server. Use `agent-browser --session <your-name>`; screenshot 1440x900, 768x1024, 390x844, 360x640 at several scroll points; fix overlap, clipping, sideways scroll, unreadable text.
Report in ≤6 lines: story and interaction (one sentence each), screenshot paths, anything unverified.
```

## Gotchas

- Floats from trig or `Math.random` in render cause hydration errors. Round with `toFixed`, use fixed positions.
- Rotating or wide elements cause sideways scroll on phones. Use `overflow-x-clip` on the section.
- Agents take screenshots mid-edit. Re-take them after the agent reports done.
- Dev servers die at the background time limit. Check the server before reviewing.
