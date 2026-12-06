---
name: pr-stack
description: Show open PRs as a dependency tree with the session that owns each, and the merge order. Use when the user asks "what depends on what", "merge order", "stack", or what to finish first.
---

# PR stack

1. Run `node <this skill's base directory>/pr-stack.js` in the repo (add `--all` for everyone's PRs). It nests a PR under the PR whose head branch is its base.
2. Match each PR's branch to a session: `mcp__ccd_session_mgmt__list_sessions` with `{"linked": true}`, and for sessions outside the linked set, a search by branch name. Add the session link after the PR line.
3. Show the tree in a code block, then the merge order: leaves under a base branch first, in depth order. Flag a PR whose parent is merged or closed but whose base wasn't retargeted.

## Keeping the tree true

- Work that depends on an unmerged PR is opened as a PR **at once**, with `--base <parent head branch>`. Don't hold it unpushed until the parent merges.
- Its body starts with `Stacked on #<parent> — merge that first.`
- Its session title starts with `#<own PR> · ↳ after #<parent> · ` (every PR-owning session starts with `#<PR> · `; ✓ merged, ✗ closed).
- When the parent merges, GitHub retargets the child to the parent's base. Retarget by hand only if that didn't happen; never rebase or force-push to do it.
