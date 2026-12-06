---
name: task-implement
description: Implement an approved ticket plan iteration by iteration, without committing. Use when the user runs /task-implement or asks to start implementing an approved ticket plan.
disable-model-invocation: true
---

# task-implement

Stage 4 of `task-flow`. Carry out the **approved** plan from `/task-plan`. Read the task-flow config first (see the `task-flow` skill, "Config").

## Recover context

- Ticket key: from the current branch or the user.
- Plan: the approved plan file or plan in context. If neither is available, fall back to the "Implementation plan (TODO)" comment on the ticket.
- Check that the feature branch is checked out in the workspace's repos (`git branch --show-current`). If it isn't, stop and point to `/task-prepare`.
- Edit only the repos the plan names, in the current workspace's folders (often worktrees), not other checkouts.

## Guardrails

- **Never run `git add` or `git commit`.** The user commits.
- Follow each repo's own conventions (`AGENTS.md`, `CLAUDE.md`).
- Run the config's **Checks** on what you changed, and fix what you introduced.

## Workflow

One iteration at a time:

1. Say which checklist item you're on.
2. Implement it in the relevant repos.
3. Run the checks.
4. **Stop at the end of the iteration:** report what changed and which items are done, then ask before starting the next one (`AskUserQuestion`).

## Hand-off

When the plan is done and the user has committed, offer the optional review (see `task-flow`) or going straight to `/task-ship`, and let the user choose.
