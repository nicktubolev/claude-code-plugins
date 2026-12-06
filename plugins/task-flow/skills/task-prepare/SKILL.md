---
name: task-prepare
description: First stage of the task flow - create the feature branch for a ticket from the base branch in every repo of the current workspace. Use when the user runs /task-prepare <TICKET> or asks to set up branches for a ticket.
disable-model-invocation: true
---

# task-prepare

Stage 1 of `task-flow`. Create the feature branch in every repo of the current workspace so implementation can start. Read the task-flow config first (see the `task-flow` skill, "Config").

## Inputs

- **Ticket key** (required), in the config's key format.
- **Repos:** every repo from the config's **Repos** table that is open in the current workspace (main checkouts or worktrees). Ask only if it's unclear which are open.

## Branch name and base

- Name from the config's **Branch name** format. Pick `feat` or `fix` from the ticket type, using the config's bug-or-feature rule. The user may override it.
- Base: the config's base branch, unless the user names another.

## Steps

In each repo:

1. `git fetch origin`.
2. If uncommitted changes would be lost, stop and warn.
3. `git checkout -b <branch> origin/<base>`. If the branch already exists, check it out instead and say so.

Then move the ticket to the "branches created" status (see `task-flow`, "Moving the ticket").

## Output

The branch name and path for each repo. Branches exist in every repo of the workspace, but only the ones with real changes get a PR. Point to `/task-fetch`. Commit nothing.
