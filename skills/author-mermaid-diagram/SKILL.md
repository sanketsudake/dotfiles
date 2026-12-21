---
name: author-mermaid-diagram
description: >-
  Fixes a mermaid diagram that renders too wide or unreadable in a narrow
  content column on a static-site page.
  Use when adding or fixing a mermaid diagram in a Hugo (or other
  static-site) page, or on triggers "add a diagram", "mermaid", "diagram is
  too wide".
  Covers the width rule, layout direction, the semantic color palette, and
  the browser viewBox check.
license: Apache-2.0
metadata:
  author: sanketsudake
  version: "1.1"
---

# Authoring Mermaid diagrams

## Start with the reader's question

Identify the decision, interaction, or change of state the reader needs to understand.
Trace the arrows against the source and the nearby text.
Check counts, ownership, retries, and failure paths.
Label examples as examples when other outcomes are possible.

Use the site's existing Mermaid fence or shortcode.
For generated pages, change the source or shared renderer so the next import keeps the fix.

## Keep diagrams readable inline

Readers must be able to read each diagram without clicking or zooming.
Apply both limits to every diagram, including those in Hugo shortcodes.

- Aim for a natural SVG `viewBox` width of 900 px or less.
  Do not exceed 950 px.
- Keep rendered labels at least 14 CSS px on phones and desktops.
  A 900 px diagram scaled to a 350 px column reduces a 16 px label to about 6 px.

## Choose the diagram type and layout

- Use `flowchart TB` for decisions and flows.
  Use `LR` only for short mappings such as pods to buckets.
  Use at most 3 nodes per row and 4 words per edge label.
  Split diagrams with more than 12 nodes at a decision or handoff.
- Use `sequenceDiagram` for message order.
  Use `autonumber` and never number messages manually.
  Limit each sequence to 4 participants and use short names.
  Check long messages, self-calls, and notes after wrapping.
- Use `stateDiagram-v2` for lifecycles.
  Label the event that causes each transition.
- Do not use `classDiagram`.
  It rarely fits a narrow content column.

Show shared work once and separate its outcomes.
Keep separate paths when they represent distinct actors, ordering, or side effects.
Avoid side-by-side subgraphs.
Mermaid ignores a subgraph's local direction when its nodes have external edges.

For numbered flowchart steps, use `-->|"<b>1.</b> Read"|`.
Use plain digits if the renderer does not support HTML labels.
Never use circled digits such as ①②③.

## Make meaning independent of color

Give the diagram a short `accTitle` and an `accDescr` that states the result.
Include enough context in the page for readers who cannot see the diagram.
Use words, shapes, or line styles to distinguish roles even in grayscale.

Use these flowchart classes with white text.
The lowest text contrast in this set is 5.47:1.
Check custom pairs for at least 4.5:1 and inspect arrowheads, edge labels, and sequence numbers in both themes.

| Class | Role | Fill | Stroke |
|---|---|---|---|
| `leader` | Active owner | `#0f766e` | `#115e59` |
| `standby` | Waiting or inactive | `#475569` | `#334155` |
| `lease` | Lock, lease, bucket | `#92400e` | `#78350f` |
| `resource` | Object being acted on | `#be123c` | `#9f1239` |
| `external` | Other system or API | `#51459b` | `#40377c` |
| `process` | Action or decision | `#0369a1` | `#075985` |

Declare only the roles in use and assign every node.
Put `classDef` and `class` at the bottom of the diagram, before the closing fence or shortcode.
If the diagram has subgraphs, put these lines after the last `end`.
For sequences, use the renderer's theme settings for actors, messages, and notes.

```mermaid
flowchart TB
    accTitle: Which pod handles a key?
    accDescr: Only the pod that holds the bucket's Lease reconciles the key.
    A{Hold the Lease?} -->|Yes| B[Reconcile key]
    A -->|No| C[Skip key]
    classDef process fill:#0369a1,stroke:#075985,color:#fff
    classDef leader fill:#0f766e,stroke:#115e59,color:#fff
    classDef standby fill:#475569,stroke:#334155,color:#fff
    class A process
    class B leader
    class C standby
```

## Verify the rendered page

Run the site preview (`hugo server` for Hugo) and wait for Mermaid to finish.
With Docsy, restart `hugo server` after editing `body-end.html` or another hook partial.
Live reload can serve a cached partial.
Check the real content column at phone and desktop widths with the sidebars open.

Run this in the preview's browser console.
Adapt the selector if the theme uses another wrapper.

```js
Array.from(document.querySelectorAll('.mermaid'), (box, index) => {
  const svg = box.querySelector('svg');
  if (!svg || svg.querySelector('.error-icon, .error-text')) {
    return { index, error: 'Missing or invalid diagram' };
  }
  const viewBoxWidth = svg.viewBox.baseVal.width;
  if (!viewBoxWidth || !svg.getBoundingClientRect().width) {
    return { index, error: 'Missing viewBox or hidden diagram' };
  }
  const sizes = [];
  for (const el of svg.querySelectorAll('text, text *, foreignObject *')) {
    // Measure the element that owns the text, including nested tspan and HTML labels.
    const hasText = Array.from(el.childNodes).some(n => n.nodeType === 3 && n.data.trim());
    if (!hasText || !el.getBoundingClientRect().width) continue;
    const matrix = el.closest('text, foreignObject').getScreenCTM();
    if (!matrix) return { index, error: 'Cannot measure label scale' };
    const scale = Math.hypot(matrix.c, matrix.d);
    sizes.push(parseFloat(getComputedStyle(el).fontSize) * scale);
  }
  if (!sizes.length) return { index, error: 'No measurable labels' };
  const smallestLabelPx = Math.min(...sizes);
  return {
    index, viewBoxWidth, columnWidthPx: box.clientWidth, smallestLabelPx,
    tooWide: viewBoxWidth > 950,
    textTooSmall: smallestLabelPx < 14,
    scrolls: box.scrollWidth > box.clientWidth + 1,
    pageOverflow: document.documentElement.scrollWidth > innerWidth + 1
  };
})
```

- Compare the rendered count with the source.
  Resolve every error and fix every `tooWide`, `textTooSmall`, or `pageOverflow` result.
  Check HTML labels visually if CSS transforms inside a `foreignObject` change their scale.
- Check screenshots for clipped labels, crossings, overlapping arrows, and lost contrast.
  Shorten labels or split a diagram before reducing type size.
- If `scrolls` is true, split the figure first.
  If the figure must stay together, allow keyboard scrolling inside it and show a visible hint.
  Both size limits still apply.
- If zoom is available, test opening, panning, refitting, Escape, and focus return.
  Preserve SVG IDs used by styles and markers and avoid duplicate IDs while zoomed.
- Report the sizes, themes, and diagrams tested and any remaining limitations.

## Common mistakes

| Symptom | Cause | Fix |
|---|---|---|
| The diagram exceeds 950 px or labels shrink below 14 px. | A long `LR` flow or long edge labels force a wide layout. | Switch to `TB`, shorten labels, or split the flow. |
| Subgraphs ignore `direction`. | Their nodes connect to external nodes. | Restructure the flow or split it into separate diagrams. |
| A diagram has more than 12 nodes. | It combines several decisions or stages. | Split it at a handoff. |
| A Docsy hook change has no effect. | Live reload kept the old partial. | Restart `hugo server`. |
| A zoomed diagram loses styles or arrows. | The lightbox stripped SVG IDs or broke references. | Preserve IDs and update all references when assigning unique IDs to a clone. |
