---
name: spike
description: Compiled type-level prototype of a design change, in the user's checkout, with assertions they can hover.
disable-model-invocation: true
---

# Spike

A spike is **throwaway code that answers one design question with the compiler as the judge**. It lives in the project the user has open, so they can hover every inferred type in their editor. The code is kept only as evidence; the answer is the deliverable.

For the chat-only version (snippets, nothing compiled) the user runs `/sketch`.

## Steps

1. **Write the claims.** Turn the question into claims tsc can falsify: "a populated `_owner` infers `UserDto`", "a bare one infers `DocumentRef`", "claiming a populate the query didn't do fails to compile". Done when every claim is a yes/no the compiler decides.

2. **Place one file.** `<folder of the code it replaces>/<name>.prototype.ts` in the checkout the user has open, untracked, imported by nothing. Keep the index untouched.
   If the design leans on changes this branch doesn't have (a model fix, a helper from another worktree), make the file self-contained: declare the missing types locally in the file rather than editing real code, and note each difference at the spot. Done when the file stands alone.

3. **Write the target code for real.** The actual after-state, against real models and real query shapes: not mocks, not a toy domain. Hold it to the finished-code bar:
   - lean: each fact written once, inferred types over declared ones;
   - optional stays optional: pass a field through as the model types it; add `?? x` only where the fallback carries business meaning, and say which;
   - no `any`; a cast is allowed only inside a small named helper whose signature is the contract, with a comment saying why.

4. **Write the proof section.** An exported `spike()` at the bottom that builds values from real queries (every variant the claims cover), then asserts:
   ```ts
   type Equal<A, B> = (<X>() => X extends A ? 1 : 2) extends <X>() => X extends B ? 1 : 2 ? true : false;
   type Expect<T extends true> = T;
   // eslint-disable-next-line @typescript-eslint/no-unused-vars -- compile-time assertions
   type _checks = [Expect<Equal<typeof dto.owner, UserDto>>, /* one per claim */];
   // @ts-expect-error <the claim this negative proves>
   const wrong: UserDto = bareDto.owner;
   ```
   Assert exact types with `Equal`, never a weaker property probe (`['id'] extends string` passes for the wrong type too). Done when every claim from step 1 has an assertion.

5. **Run tsc and eslint on the project.** Each failing assertion is a finding, not an obstacle. Isolate it in a minimal `probe.prototype.ts` that prints the inferred type through a deliberate mismatch (`const a: {x: typeof v} = 1;`), find the cause, then fix the design or record the claim as false. Delete probe files. Done when tsc and eslint are green, or the red is an explained verdict.

6. **Hunt the limits.** Every edge the design might not cover (populate inside an array, a nullable ref, a lean read, a consumer relying on a removed fallback) becomes a claim too: settle it with an assertion in `spike()`, a grep and count across the codebase, or a dev query. Done when each remaining open edge is one you cannot settle from here (prod data, external services).

7. **Report.** Per claim: holds / fails, with the reason for each failure and the evidence (assertion, count, query). Then:
   - the file as a clickable link, and which names to hover;
   - size versus today (lines, deleted types and helpers);
   - **Unverified**: only the edges step 6 could not settle, each with the check that would;
   - how the file differs from the real target (local stand-in types);
   - the file is untracked and imported by nothing; delete it when done.

## TypeScript gotchas met in spikes

- **Property access on a generic collapses to its constraint** when passed as an argument: inside `<T extends Lean<Workflow>>(w: T)`, `f(w._owner)` infers from the constraint and loses the caller's populate. Pass the parent plus key, `f(w, '_owner')`, so `T[K]` stays tied to `T`. Same for `w.items.map(...)`: the element type is the constraint's.
- **A conditional whose check type is concrete** (`Types.ObjectId extends V ? …`) can resolve early; put the generic on the checked side, bracketed: `[Extract<V, X>] extends [never] ? … : …`.
