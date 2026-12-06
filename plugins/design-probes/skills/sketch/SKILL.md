---
name: sketch
description: Show in chat how a design change would look, as code snippets drawn from the real files. Nothing written or compiled.
disable-model-invocation: true
---

# Sketch

A sketch is **the after-state of a design change, shown in the response**: code the user reads in chat to judge the shape before anyone builds it. The project is left as found; a throwaway probe is the only file you write, and it is deleted before you answer. For a compiled, hoverable version the user runs `/spike`.

## Steps

1. **Read the real files first.** Every file the sketch replaces, plus the models and helpers it depends on. The sketch rewrites that code, so field names, optionality and helpers come from the source, never from memory. Done when each snippet you plan has its source file open.

2. **Pick the representative case.** The one file that exercises the hard part of the design (refs, generics, the populated variant), shown whole. One complete file beats fragments of five. Add a short second snippet only for a piece the first can't show (a helper, a call site).

3. **Write the snippets at the finished-code bar:**
   - lean: each fact written once, inferred types over declared ones;
   - optional stays optional: pass a field through as the model types it; add `?? x` only where the fallback carries business meaning, and say which;
   - no `any`; a cast only inside a small named helper, with the reason.
   Mark every deletion by name ("`DtoView`, `WorkflowRefs`: deleted").

4. **Show the difference.** A short table, today versus sketch: lines, how many times each fact is written, what the types guarantee, what gets deleted. Numbers come from `wc -l` or a count, not an estimate.

5. **Verify every claim you can settle yourself.** Before answering, list each claim the sketch rests on and settle it:
   - about the code (who calls it, `instanceof` uses, which consumers read a field): grep and count;
   - about the data (does any document lack the field): query dev;
   - about the types (does tsc infer `UserDto` inside the generic): a minimal probe file next to the real code, `tsc --noEmit`, then delete it.
   Report each as **Verified** with its evidence (the count, the inferred type). Done when the only claims left open are ones you cannot settle from here (prod data, runtime behaviour behind an external service); list those under **Unverified** with the check that would settle each, and offer `/spike` if a type-level claim needs a hoverable proof.
