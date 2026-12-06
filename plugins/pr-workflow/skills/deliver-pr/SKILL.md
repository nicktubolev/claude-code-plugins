---
name: deliver-pr
description: Finish a PR after opening it - a still-relevant check against other PRs and the coordinator, an approval gate, then simplify, then up to four review-and-fix passes, without stopping in between. Use right after opening a PR in any repo, or when the user says "deliver", "finalize" or "polish" a PR.
---

# Deliver a PR

A relevance check, then three stages, each also invocable alone: the gate, `simplify`, `review-pr`. After the gate, run them back to back. the user is not interrupted until the final report.

Tokens are scarce: spend an agent run only when it can change the outcome. Scale every stage to the diff, and skip a run whose answer you can get by checking the code yourself. Pick the cheapest model that can do the job: `model: "haiku"` for simplify angles, lookups and narrow re-checks of a small fix; `review-pr` sizes its own reviewers.

## 0. Still relevant?

Many sessions and PRs run in parallel and merge in any order, so by the time a PR reaches delivery, another PR may already have done its work or made it unnecessary. Check that before spending anything on it. Run the check again whenever this skill is invoked on a PR opened in an earlier turn.

1. **Base moved?** Fetch the base. Look at `git log HEAD..origin/<base>` for the PR's files and concept, and run `git merge-tree --write-tree HEAD origin/<base>` to check for conflicts.
2. **Done elsewhere?** Grep the base for the fix itself, not only its file names: the same call, constant or guard landing somewhere else counts. List the open and recently merged PRs that touch the same files (`gh pr diff <n> --name-only`), and read any that overlap.
3. **Premises still true?** Every fact the PR body's "why" depends on (another PR's constant, a timeout, a prod number) must still hold in the base or in the open PR it cites.
4. **Ask the coordinator**, unless the user invoked delivery. Their call already says the PR is wanted, so skip this step. If this session was started by another session, send it one `SendMessage`: what the PR does, what checks 1–3 found, and "is this still wanted?". Then end the turn and wait for its answer. If the parent is archived, send it to the nearest live session above it. If there is no live parent, put the same question to the user in the gate. Never treat silence as yes.

Outcome:

- **Still valid:** put one line in the gate saying what you checked.
- **Partly superseded:** trim the PR to what is still needed, and say what was dropped and why.
- **Obsolete:** don't deliver it. Recommend closing it, with the PR or commit that made it redundant, and wait for the user. Never close it yourself.

## 1. Gate

Skip the gate when the user invoked delivery himself ("pr-delivery", "deliver", `/deliver-pr`): that call is the Proceed. Report step 0's result in one line and go straight to simplify. Stop only if step 0 found the PR partly superseded or obsolete.

Otherwise, ask in plain text (a go-ahead is a simple question, no widget):

- **still relevant**: one line on what step 0 checked and found, plus the coordinator's answer;
- **what changed**, in plain words, a few bullets;
- **why**: the requirement it meets and the reason for each non-obvious choice;
- the PR link;
- buttons: **Proceed** (simplify and review, autonomously) and **Hold**.

Stop until they answer. If they pick Hold or gives feedback, act on it and present the gate again. Proceed is the go-ahead for every stage below: commit and push to this PR's branch without asking again.

## 2. Simplify

Invoke `simplify` on the branch's diff against its base (`git diff origin/<base>...HEAD`), not only uncommitted changes. For a small diff (a few hundred lines, one or two source files), do the four simplify angles yourself in one read instead of starting agents. Then run the targeted checks (typecheck, lint on the touched files, focused tests). Commit as `refactor: simplify ...` and push. If nothing changed, note that and move on.

Readability outranks terseness here and in every review fix: skip any simplification or dedup that makes a call site harder to read (a ternary replacing an explicit `if`, a helper hiding two clear lines, an unnamed `if (!(await …))`).

## 3. Review loop

At most four passes: the main pass, then up to three follow-up passes.

Each pass:

1. Run `review-pr`: the main pass reviews the whole diff. A follow-up pass reviews only the delta since the last reviewed commit, with the lens the fixes touch (behaviour change: bugs and/or spec; refactor or test-only: quality). Verify the findings yourself. The agents never see earlier passes' findings or fixes.
2. Sort each surviving finding:
   - **fix**: clearly right and within the PR's scope. Fix it.
   - **needs the user**: a behaviour or scope choice, a breaking change, a prod-data question, or a disagreement between agents that the code doesn't settle. Park it with your recommendation.
   - **dismiss**: a false positive, or out of scope. Keep it with a one-line reason; out-of-scope work becomes a follow-up.
3. If there are fixes, apply them, run the targeted checks, commit as `fix: address review pass N` and push.
4. Stop when a pass has nothing to fix. Also stop, without another pass, when the last fixes were small and self-verifiable (message text, renames, test tweaks, removing a hunk): check them yourself (targeted tests, a `git merge-tree` or grep) and note the skipped pass in the report. Run a follow-up pass only when a fix changed behaviour or touched code no agent has reviewed.

Keep agent briefs lean: point at the diff file instead of pasting, ask for findings only, and cap the output ("under 300 words").

A parked item that blocks the rest of the loop (the remaining fixes depend on its answer) is the only reason to ask mid-run. Ask with one card, then continue.

## 4. Final report

Put the outcome line as the first line of the PR body, replacing an older one. `<model>` is your own model name from the system prompt (e.g. `Opus 5.5`), and N is the number of passes run:

- clean: `> ✅ Review: approved after N passes · <model>`;
- pass limit hit: `> ⚠️ Review: open after N passes · <model>`.

At the end of the body, add a short "Delivery" section: the simplify result and what each pass fixed. Then report to the user, starting with the same outcome line:

- the PR link and the commits by stage;
- what each pass fixed, and what was dismissed (count and why);
- **budget**: either "clean after pass N" or "**pass limit hit, still open:**" with each remaining finding listed;
- each parked item as a `present-decisions` card, with your recommendation first;
- follow-ups, as session cards.

Never force-push, resolve review threads, or merge.
