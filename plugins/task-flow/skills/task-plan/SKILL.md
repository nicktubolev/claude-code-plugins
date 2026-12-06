---
name: task-plan
description: Planning stage of the task flow - research read-only in plan mode, clarify, produce a plan, then (after approval) post an outcomes-only checklist to the ticket. Use when the user runs /task-plan or asks to plan a ticket.
disable-model-invocation: true
---

# task-plan

Stage 3 of `task-flow`. Plan in the harness's own plan mode, then post the agreed outcomes to the ticket. Feature branches already exist in every repo (from `task-prepare`), so a key output of this stage is **which repos actually change**: only those get a PR. Read the task-flow config first (see the `task-flow` skill, "Config").

## Recover context

The ticket key comes from the current branch, the `/task-fetch` summary or the user. Fetch the ticket again if its details aren't in context.

## 1. Enter plan mode

Use the harness's read-only plan mode (Claude Code: `EnterPlanMode`, or Shift+Tab; Cursor: Plan Mode). If it can't be entered, ask the user to switch it on. Plan mode means no code edits and no git changes.

## 2. Plan

Research the codebase, ask clarifying questions and wait for the answers (never guess at unclear requirements), then write the plan:

- **Match scope to size.** A small task is a single outcome to-do. Default to fewer to-dos.
- Keep to-dos outcome-focused, simple and short.
- **Mark testing and verification steps** (a "Testing" section or `[test]` items) so they stay out of the ticket.
- **Name the repos that change.** Only those get a PR in `task-ship`; the other prepared branches are left alone.

## 3. Approval

The user reviews, edits and approves the plan. Nothing is written to the tracker during planning.

## 4. Post to the ticket (after approval)

Leave plan mode first, since it can't write to the tracker. Then:

1. Turn the approved plan into an **outcomes-only checklist**, leaving out testing, verification and implementation steps. A small task is one item.
2. Show the exact comment: the title **"Implementation plan (TODO)"** plus the checklist.
3. Ask the user to confirm it (`AskUserQuestion`); they may edit it first.
4. Post it with the config's **Post a comment** operation. A comment never overwrites the description.

## 5. Suggest a commit message

End by suggesting a short commit message in the config's **Commit message** format, lowercase and with no trailing period. Committing stays with the user.

## Hand-off

Point to `/task-implement` and name the repos the plan changes. No code changes happen in this stage.
