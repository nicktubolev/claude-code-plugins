---
name: present-decisions
description: Present decisions the user has to make as a simple visual card widget, one card per decision with before/now pills and clickable choice buttons. Use only for decisions that need a technical picture to understand (behaviour change, trade-off between designs, scope with consequences), or when the user asks "any decisions for me?". A simple yes/no or go-ahead ("run it?", "merge order ok?") is one plain sentence, no widget.
---

# Present decisions

**Not for simple questions.** A plain approval or yes/no gets one short sentence in text. The widget is only for choices that need a technical explanation to decide.

the user reads decisions visually, not as prose. Long explanations with numbers, file names and caveats get ignored. One glance per decision.

## Format

Load `mcp__visualize__read_me` (silently, once per session), then one `mcp__visualize__show_widget` (HTML) holding every decision:

- **One card per decision.** Title = the question in plain words, ≤12 words. Number them.
- **Picture, not paragraph.** Pick whatever shows it fastest:
  - pill rows: `Before` vs `Now` (pills joined by `ti-arrow-right`), or "which ones are affected";
  - a small step strip (1 → 2 → 3) for an order of operations or a deploy sequence;
  - a tiny inline SVG schema (≤5 boxes) when the decision is about where something lives or flows.
  - a short code snapshot (≤8 lines per side, `<pre>` in `var(--font-mono)`, 12px, `--surface-1` background), e.g. before/after of the call site, when the choice is about how code reads or behaves.
  Color only for meaning: success = works, danger = fails, warning = changed, accent = in scope.
- **One gray line under the picture**, ≤25 words: why it's safe/unsafe + one number at most.
- **Never omit what matters.** Simple is not lossy. If a choice is irreversible, touches prod, breaks something for users or the frontend, rests on unmeasured data, or costs real time, show it as a warning pill row (`ti-alert-triangle`, `--bg-warning`) inside that card. Before sending, check: could they pick wrong because something is missing from the card? If yes, add it.
- **Choice buttons**: 2–3 buttons, each `onclick="sendPrompt('Decision N: <choice>')"`. Put the recommended one first and mark it `(recommended)`.
- No file paths, ticket ids, or tables inside the cards; those go in the PR. Names inside a code snapshot are fine.

Outside the widget: at most one short sentence ("2 decisions; rest is done."). Never repeat the cards in text.

If there are no decisions, say so in one line; no widget.

## Skeleton

```html
<h2 class="sr-only">N decisions: …</h2>
<div style="display:flex;flex-direction:column;gap:16px;padding:8px 0">
  <div style="border:0.5px solid var(--border);border-radius:12px;padding:16px">
    <div style="font-size:16px;font-weight:500;margin-bottom:12px">1. Plain-words question</div>
    <div style="display:grid;grid-template-columns:90px 1fr;gap:10px;align-items:center;font-size:14px">
      <span style="color:var(--text-secondary)">Before</span>
      <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
        <span style="background:var(--bg-success);color:var(--text-success);padding:4px 10px;border-radius:var(--radius)">step</span>
        <i class="ti ti-arrow-right" aria-hidden="true"></i>
        <span style="background:var(--bg-danger);color:var(--text-danger);padding:4px 10px;border-radius:var(--radius)">step</span>
      </div>
      <span style="color:var(--text-secondary)">Now</span>
      <div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap">
        <span style="background:var(--bg-warning);color:var(--text-warning);padding:4px 10px;border-radius:var(--radius)">step</span>
      </div>
    </div>
    <div style="font-size:13px;color:var(--text-secondary);margin:12px 0">One line why. One number max.</div>
    <div style="display:flex;gap:8px;flex-wrap:wrap">
      <button onclick="sendPrompt('Decision 1: option A')">Option A (recommended)</button>
      <button onclick="sendPrompt('Decision 1: option B')">Option B</button>
    </div>
  </div>
</div>
```

When the widget tool is unavailable (e.g. a terminal-only session), fall back to the same shape in markdown: a numbered heading per decision, a `Before: a → b → ✗` / `Now: c` line, one why-line, and options as a short list with the recommended one first.
