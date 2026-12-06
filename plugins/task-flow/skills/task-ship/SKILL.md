---
name: task-ship
description: Push the feature branches for a ticket and open GitHub PRs with an approved short title, without committing. Use when the user runs /task-ship or asks to push and open PRs for a ticket.
disable-model-invocation: true
---

# task-ship

Stage 5 of `task-flow`. Push the feature branches and open the PRs. **Never commits.** Read the task-flow config first (see the `task-flow` skill, "Config").

## Recover context

- Ticket key: from the current branch, which must match the config's **Branch name** format.
- Repos: the config's **Repos** table. If they're worktrees, find them with `git worktree list`.

## Ship only the repos that changed

For each prepared repo, check whether the branch is ahead of its base (`git log origin/<base>..HEAD --oneline`). Push and open a PR only for repos with commits.

## Preconditions

If `git status` shows changes that belong in the PR, stop and ask the user to commit them first.

## 1. PR title first

Write a title in the config's **PR title** format, short and plain, from the ticket summary and the actual changes. Let the user edit or approve it (`AskUserQuestion`). Open no PR before the title is approved. With several repos, confirm one shared title or one per repo.

## 2. Push

In each repo: `git push -u origin <branch>`.

## 3. Open the PR

Ask which branch the PR targets (`AskUserQuestion`), offering the config's **PR target branches** plus "another branch". Don't assume a default. Then:

```
gh pr create --base <target> --head <branch> <config PR defaults> \
  --title "<approved title>" \
  --body "$(cat <<'EOF'
## Summary
- <what was done>
EOF
)"
```

Keep the summary to what was done: one bullet per actual change, no rationale and no restated title.

## Output and hand-off

Return the PR URLs. Never run `git add` or `git commit`.

Move the ticket to the "PRs opened" status (see `task-flow`, "Moving the ticket"). If you later see a PR merged and deployed, move it to the matching status too.
