---
name: review-pr
description: Review a PR (or branch/diff) with one fresh-context agent covering bugs and breaking changes, code quality, and spec and backward compatibility (two agents only for a large or risky diff), then verify its findings and present what survives. Use whenever the user asks to review a PR, a branch, "this", "that", or "the changes", in any repo, including PRs you wrote yourself.
---

# Review a PR

Never review inline in the main context: the reviewer starts fresh and knows only its brief, so it is not anchored on the author's reasoning. Agents run in the background, read-only.

Tokens are scarce. Most of an agent's cost is reading the diff and the code around it, and every extra agent pays that again. One agent covers all three lenses by default.

## 1. Pick the size

| Diff | Agents |
|---|---|
| Prose, docs, skills, config only | one, `model: "haiku"` |
| Default | one, `model: "sonnet"` |
| Large (roughly 800+ changed lines) or risky (stored data, migrations, auth, deploy-time overlap) | two in one message: bugs + spec on the default model, quality on `sonnet` |

A re-review after fixes gives one agent only the delta since the last reviewed commit (`git diff <reviewed-sha>..HEAD`) and the lens the fixes touch. Skip it when the fixes are small enough to verify yourself, and say so.

## 2. Gather (main context, a few commands)

- Checkout path on the PR branch (a worktree if one exists), base branch, PR number and repo.
- Write the diff to the scratchpad: `git diff origin/<base>...HEAD > <scratchpad>/pr<N>.diff`.
- Save the PR body: `gh pr view <N> --json body -q .body > <scratchpad>/pr<N>-body.md`.
- The requirement in plain words, item by item: ticket, original task brief, or the user's ask. Not the PR body.

## 3. Brief

`subagent_type: "general-purpose"`. Every brief contains:

- the checkout path, the diff file, the base branch;
- "Read-only: no edits, no git writes, no GitHub comments, no DB writes";
- the requirement as a numbered list, as given to the author;
- "the PR body is claims to verify, not facts";
- a reading budget: "start from the diff; open surrounding code only where a hunk's correctness depends on it; search only for callers of changed signatures; run a focused test only to confirm a specific finding";
- the output: findings most severe first, each with file:line, a concrete failure scenario (input or state, then the wrong result), severity and confidence; a met / partly / not met line per requirement item; "say plainly if nothing serious; no praise; under 400 words".

Never include your own conclusions, earlier verdicts, or "I think X is fine". An agent handed a hypothesis tends to confirm it.

The lenses, all in the one brief unless the size table splits them:

- **Bugs, breaking, security**: stored data written by the old code, deploy-time overlap (old and new versions running together), error-status changes, missed callers of changed signatures, behaviour the deleted code provided that is now silently lost.
- **Code quality**, the owner's standards from `~/.claude/CLAUDE.md`:
  - readability first: longer is fine if clearer; explicit `if` over ternaries with side effects; named results over `if (!(await …))`; never recommend folding readable lines into a helper or ternary just to dedupe;
  - no `any`, no casts, prefer inferred types;
  - no duplication, a single source per fact, enums over magic strings;
  - comments only for a non-obvious why, one line, no ticket ids, dates or history, no measured numbers;
  - YAGNI, no dead code left behind, focused tests not slop.
- **Spec and compat**: trace the requirement's edge cases end to end; `git show origin/<base>:<path>` compares before and after.

## 4. Verify, then present

- Check each finding against its cited lines; don't re-review the whole diff. Drop false positives, merge duplicates, note where two agents disagree.
- Report the survivors ranked by severity: one line each, with file:line and the scenario. Report what was dropped in one line (count and why).
- Anything that needs a choice (fix now, defer, dismiss) goes through `present-decisions` cards. Never start fixing on your own initiative, unless it is your own PR and the fix is clearly right. Even then, list what you changed.
- If nothing survives, say so in one line.
- Inside `deliver-pr`, skip the cards and the report: hand the verified survivors back to its review loop, which fixes them, parks them or dismisses them.
