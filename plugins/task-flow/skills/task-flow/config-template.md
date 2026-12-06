# task-flow config

<!-- Copy to .claude/task-flow.md in the workspace root (or ~/.claude/task-flow.md) and fill in.
     The example values show a Jira setup; replace them with your own. -->

## Tracker

- **Name:** Jira
- **Ticket key format:** `PROJ-123` (regex `[A-Z]+-\d+`)
- **Fetch a ticket:** Atlassian MCP `getJiraIssue` with `responseContentFormat: "markdown"`, fields summary, description, issuetype, status, priority, labels, components, parent, subtasks
- **Post a comment:** Atlassian MCP `addCommentToJiraIssue` with `contentFormat: "markdown"`
- **Move status:** Atlassian MCP `getTransitionsForJiraIssue`, then `transitionJiraIssue` with the transition whose target is the status
- **If no transitions are offered:** assign the ticket to the user and add it to the active sprint, then retry
- **Bug or feature:** issue type `Bug` is a fix; anything else is a feature

<!-- Other trackers, for example:
     Linear: Linear MCP `get_issue`, `create_comment`, `update_issue` with `stateId`.
     GitHub Issues: `gh issue view <n> --json title,body,labels,state`, `gh issue comment`, labels or a Projects field for status. -->

## Repos

| Repo | Path | Role |
|---|---|---|
| api | `~/Projects/api` | backend |
| web | `~/Projects/web` | frontend |

When a workspace holds worktrees of these repos, work in the worktrees.

## Git and PRs

- **Base branch for new work:** `main`
- **Branch name:** `<feat|fix>/<KEY>`
- **Commit message:** `<feat|fix>: [<KEY>] short description`
- **PR title:** `[<KEY>] short description`
- **PR target branches to offer:** `dev`, `main`
- **PR defaults:** `--assignee @me`; reviewers: none
- **Checks before finishing a stage:** each repo's lint and typecheck scripts

## Statuses

| Milestone | Status |
|---|---|
| Branches created (work starts) | In Progress |
| PRs opened | Code review |
| PR merged and deployed | To Test |
