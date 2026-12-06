---
name: task-fetch
description: Fetch a ticket from the task tracker set up in the task-flow config and summarize it as the starting point of the task flow. Use when the user runs /task-fetch <TICKET> or asks to pull or start a ticket.
disable-model-invocation: true
---

# task-fetch

Stage 2 of `task-flow`. Fetch the ticket and produce a short summary that the later stages reuse. Read the task-flow config first (see the `task-flow` skill, "Config"). This stage is read-only: no git changes, nothing written to the tracker.

## Steps

1. Fetch the ticket with the config's **Fetch a ticket** operation.
2. Read the description carefully, including acceptance criteria and linked context.

## Output (always show this)

```
Ticket: <KEY> — <summary>
Type: <feat | fix>          # from the config's bug-or-feature rule
Status: <status>
Repos (guess): <names from the config's Repos table>
Problem: <2–4 sentence plain-language restatement>
Acceptance criteria: <bullets, or "none stated">
Open questions: <anything ambiguous, or "none">
```

When it's unclear which repos the ticket touches, ask.

## Review and edit

Ask the user to review and edit the summary (`AskUserQuestion`). Apply their corrections; the edited version is what later stages use. Don't hand off until they're happy with it.

## Hand-off

Once the summary is approved, point to `/task-plan`. Don't continue on your own.
