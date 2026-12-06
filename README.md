# Claude Code plugins

The skills and hooks I use every day with [Claude Code](https://claude.com/claude-code), packaged as a plugin marketplace. They share one idea: the agent should check its own work with evidence (a fresh-context reviewer, the compiler, a grep count) before it asks me to decide anything.

## Install

```
/plugin marketplace add nicktubolev/claude-code-plugins
/plugin install pr-workflow@nicktubolev
```

Install each plugin on its own. They work independently, except that `deliver-pr` calls `review-pr` and the built-in `simplify`, and its final report uses `present-decisions` cards when `design-probes` is installed.

## Plugins

### pr-workflow: from an opened PR to a reviewed one

| Skill | What it does |
|---|---|
| `review-pr` | Reviews a PR, branch or diff with one fresh-context agent covering bugs, code quality and spec compatibility (two agents for a large or risky diff). The agent never sees the author's reasoning, so it isn't anchored on it. Each finding is then checked against the cited lines before it's reported. |
| `deliver-pr` | Finishes a PR after it's opened. It checks that no other PR has made it unnecessary, asks for one go-ahead, then runs `simplify` and up to four review-and-fix passes without stopping, and writes the outcome into the PR body. |
| `pr-stack` | Prints open PRs as a dependency tree (a PR nests under the PR whose head branch is its base) and gives the merge order. The tree comes from `pr-stack.js`, a small script over `gh pr list`. |

### task-flow: from a ticket to a PR, one gate at a time

Five stages, each also runnable on its own. The agent stops for approval between stages and never commits; you commit between implement and ship.

| Skill | What it does |
|---|---|
| `task-flow` | Runs the stages below in order, moves the ticket's status as each milestone is reached, and resumes mid-flow from the branch and ticket state. |
| `task-prepare` | Creates the feature branch from the base branch in every repo of the workspace. |
| `task-fetch` | Fetches the ticket and agrees on a short summary: problem, acceptance criteria, open questions. |
| `task-plan` | Plans in read-only plan mode, names the repos that change, and posts an outcomes-only checklist to the ticket after approval. |
| `task-implement` | Implements the approved plan one iteration at a time, running the checks and stopping after each iteration. |
| `task-ship` | Pushes only the repos with commits and opens PRs with an approved title and a short summary. |

The flow works with any tracker. On first run, `task-flow` fills in a config file (`.claude/task-flow.md`) from [`config-template.md`](plugins/task-flow/skills/task-flow/config-template.md): how to fetch, comment on and move a ticket (Jira, Linear and GitHub Issues examples are included), plus the repos, branch and title formats, PR defaults and the status for each milestone.

### design-probes: check a design before building it

| Skill | What it does |
|---|---|
| `sketch` | Shows the after-state of a design change in chat as code drawn from the real files, with a today-versus-sketch comparison. Every claim is either verified (grep count, a compiled probe) or listed as unverified with the check that would settle it. Nothing is written to the project. |
| `spike` | Writes a throwaway TypeScript file in the user's checkout that answers one design question with the compiler as the judge, using `Equal`/`Expect` assertions the user can hover in the editor. |
| `present-decisions` | Shows the decisions the user has to make as visual cards, one per decision, with a before/now picture and clickable choices, so a decision can be made at a glance. |

`sketch` and `spike` set `disable-model-invocation`, so they run only when you type `/sketch` or `/spike`.

### session-checkpoint: keep what `/compact` would lose

Run `/compact checkpoint [focus]` instead of plain `/compact`. A `PreCompact` hook gives the transcript tail to a headless `claude -p` call, which writes down only what a summary would blur: decisions and their reasons, exact IDs, paths and commands, and what was tried and failed. A `SessionStart` hook then points the new context at those notes. Plain `/compact` is unaffected.

Needs `jq` and the `claude` CLI on `PATH`.

## Layout

```
.claude-plugin/marketplace.json     lists the plugins
plugins/<plugin>/.claude-plugin/    plugin manifest
plugins/<plugin>/skills/<skill>/    SKILL.md, plus any script the skill runs
plugins/session-checkpoint/hooks/   hooks.json and the two hook scripts
```

## License

MIT
