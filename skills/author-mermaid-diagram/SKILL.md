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

- Use `flowchart TB` for decisions and flows.
  Try `LR` for short mappings such as pods to buckets.
  Start with three nodes per row, four words per edge, and twelve nodes per figure at most.
  Split a crowded graph at a decision or handoff.
- Use `sequenceDiagram` for message order.
  Start with `autonumber` and up to four short participant names.
  Check long messages, self-calls, and notes after wrapping.
- Use `stateDiagram-v2` for lifecycles.
  Label the event that causes each transition.

Show shared work once and separate its outcomes.
Keep separate paths when they represent distinct actors, ordering, or side effects.
Avoid parallel subgraphs with external edges because Mermaid can ignore their local direction.
For numbered flowchart steps, use plain digits or `-->|"<b>1.</b> Read"|` if the renderer supports HTML labels.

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
Put the definitions and assignments after the last subgraph's `end`.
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

Run the site preview and wait for Mermaid to finish.
Restart the server if a cached theme partial hides the change.
Check the real content column at phone and desktop widths with the sidebars open.
A 900 px viewBox scaled into a 350 px column reduces a 16 px label to about 6 px.

Run this in the preview's browser console.
Adapt the selector if the theme uses another wrapper.

```js
Array.from(document.querySelectorAll('.mermaid'), (box, index) => {
  const svg = box.querySelector('svg');
  if (!svg || svg.querySelector('.error-icon, .error-text')) {
    return { index, error: 'Missing or invalid diagram' };
  }
  const matrix = svg.getScreenCTM();
  const scale = Math.hypot(matrix.a, matrix.b);
  const labels = svg.querySelectorAll('.nodeLabel, .edgeLabel p, text:not(.sequenceNumber)');
  const sizes = Array.from(labels)
    .filter(el => el.textContent.trim() && el.getBoundingClientRect().width)
    .map(el => parseFloat(getComputedStyle(el).fontSize) * scale);
  return {
    index, natural: Math.round(svg.viewBox.baseVal.width), column: box.clientWidth,
    smallestLabelPx: sizes.length ? +Math.min(...sizes).toFixed(1) : null,
    scrolls: box.scrollWidth > box.clientWidth + 1,
    pageOverflow: document.documentElement.scrollWidth > innerWidth + 1
  };
})
```

- Compare the rendered count with the source.
  Inspect any errors, missing sizes, or labels below about 14 CSS px.
  The estimate assumes uniform scaling and excludes step numbers.
- Check screenshots for clipped labels, crossings, overlapping arrows, and lost contrast.
  Shorten labels or split a diagram before reducing type size.
- For an inherently wide figure, allow horizontal scrolling inside the figure with a visible hint and keyboard access.
  Keep the page itself within the viewport.
- If zoom is available, test opening, panning, refitting, Escape, and focus return.
  Preserve SVG IDs used by styles and markers and avoid duplicate IDs while zoomed.
- Report the sizes, themes, and diagrams tested and any remaining limitations.
