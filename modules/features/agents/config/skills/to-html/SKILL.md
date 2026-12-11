---
name: to-html
description: Create one HTML page for visual reviews, dashboards or visualizations, or when a flow, comparison or dataset is clearer than chat prose.
---

# Render a review page

Prefer chat for a short answer unless the user asks for a page.

## Compose

Start from [the template](assets/template.html). Set the title and fill the
`regen` comment with the original request, separating consecutive hyphens
with spaces. Keep exactly one Hero: date, title and one-sentence takeaway.

Choose the fewest blocks that convey the message. Copy only the relevant
examples from [the block cookbook](assets/blocks.html):

- **Stats** right after the Hero for 2–4 headline numbers.
- **Compare** for two or three alternatives; **Matrix** for many items,
  file-by-file changes or exact values.
- **Chart** for trends or distributions with more than three values. Label
  axes, start bars at zero and vary colors only for meaningful distinctions.
  Use flat charts; reserve donuts for four or more slices.
- **Diagram** for interacting parts; **Steps** for an ordered plan.
- **Callout** for one short sentence or up to three points.
- **Details** for diffs, logs or supporting material, collapsed by default.

Use only these blocks and the cookbook's inline pills, code and links.
If none fit, explain in chat rather than inventing a layout.

## Check before saving

- Make one takeaway stand out. Keep paragraphs outside Details to about
  three lines. Avoid wrapping everything in identical cards.
- Use slate for structure, emerald for good, amber for warnings, rose for
  risk and sky for information. Skip gradients, decorative shadows, emoji
  icons and clipped text effects.
- Keep Tailwind CDN and system dark mode. Use only the template's scripts.
  Keep optional sections only for diagrams, highlighted code, charts or
  a filtered Matrix with at least ten rows. The page needs CDN access.

Save one file in the current directory: `./<kebab-case-topic>.html` (default
`./note.html`). Overwrite the same slug on regeneration.

## When using Mermaid

Preserve the template's Mermaid version and security defaults. Put source
directly in `<pre class="mermaid">`. For unfamiliar diagram types, check
[the syntax reference](https://mermaid.js.org/intro/syntax-reference.html).

Use simple, nonreserved IDs and quote flowchart labels. `<pre>` parses HTML,
so encode literal `<`, `>`, `&` and `"` inside labels as `#60;`, `#62;`, `#38;`
and `#quot;`. Example: `n_call["Call foo()"] -->|"items[0]"| n_end["Result#60;User#62;"]`.

1. Load the saved page in an automated browser. Wait for Mermaid and check
   console errors and failed requests. Parsing source alone misses HTML errors.
2. Expand enclosing Details. Verify **every** diagram is visible, nonzero in
   size and shows the intended labels, not raw text or an error graphic.
   An SVG or `data-processed` alone doesn't prove success.
3. Fix failures and reload the file; Mermaid can skip processed nodes.
   If tooling or CDN access is blocked, ask for access or permission to
   deliver unverified diagrams.

## Deliver

Reply with just the absolute `file://` URL. If the user approved skipping
validation, append a warning that diagrams are unverified. Let the user
open the page.
