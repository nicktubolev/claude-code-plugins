---
name: task-flow
description: Run the full ticket dev flow end to end (prepare branches, fetch the ticket, plan, implement, ship) with an approval gate between each stage, for any task tracker set up in the task-flow config. Use when the user runs /task-flow <TICKET> or asks to start the whole flow for a ticket.
disable-model-invocation: true
---

# task-flow

Orchestrates five stage skills in order and stops for approval at every gate. Each stage also runs on its own (`/task-prepare`, `/task-fetch`, `/task-plan`, `/task-implement`, `/task-ship`).

Expects a ticket key, e.g. `/task-flow PROJ-123`. If none is given, ask for it before doing anything else.

## Config

Everything specific to a team lives in one file, the **task-flow config**: the tracker and how to call it, the ticket key format, the repos, branch and title formats, PR defaults, and the status each milestone moves the ticket to. The stage skills read it and never hard-code any of it.

Look for it in this order and use the first one found:

1. `.claude/task-flow.md` in the workspace root (per project);
2. `~/.claude/task-flow.md` (personal default).

If neither exists, set it up before stage 1: read `config-template.md` next to this skill, ask the user for each value (the tracker, its tools or CLI, the repos), and write the filled file to `.claude/task-flow.md`. Show the file and get approval before continuing.

## Stages

1. **task-prepare**: create the feature branch from the base branch in every repo of the workspace. Only the repos that actually change get a PR later.
2. **task-fetch**: fetch the ticket and agree on a short summary that later stages reuse.
3. **task-plan**: research and plan in the harness's plan mode, name the repos that change, then (after approval) post an outcomes-only checklist to the ticket.
4. **task-implement**: implement the approved plan, one iteration at a time.
5. **task-ship**: push the repos that have commits, agree on the PR title, open the PRs.

Read each stage's `SKILL.md` when you reach it instead of repeating it here.

Between stages 4 and 5, offer an optional review of the diff against the ticket. If the `pr-workflow` plugin is installed, use its `review-pr` skill with the ticket's acceptance criteria as the requirement.

## Moving the ticket

Every stage moves the ticket when it reaches its milestone. This isn't a gate: don't ask, just do it and say so in one line (`PROJ-123: In Progress → Code review`). The config's **Statuses** table maps each milestone to a status; a milestone the table leaves out moves nothing.

How to move:

1. Use the tracker's transition operation from the config. If the target isn't reachable directly, step forward through the intermediate statuses. Never move a ticket backwards or into a "won't do" status.
2. If no transitions are offered, the ticket usually isn't startable yet (unassigned, or outside the active sprint or cycle). Fix that if the config says how, then retry.
3. If the ticket is already at or past the target, leave it. If a move still fails, report the exact error and continue: a status never blocks the code work.

## Rules

- **Stop at every gate.** Don't start the next stage without the user's explicit approval (ask with `AskUserQuestion`).
- **Resumable.** If the user starts mid-flow, work out where things stand from the current branch, `git worktree list` and the ticket's status, and continue from the right stage.
- **Never commit.** No stage runs `git add` or `git commit`; the user commits between implement and ship.
- **Call the tracker before believing it is down.** A startup notice that the tracker's MCP server needs authentication is often stale. Make a real call first, and report an auth problem only if that call fails with one.
- Stop at the first blocker and report it.
