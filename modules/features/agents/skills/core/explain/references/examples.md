# Explanation examples

Use names and values from the actual case. Label invented examples like these as illustrations.

## Flow — Trace values, not just calls

```text
run(["--limit", "100"])
├── parseOptions()            → { limit: 100 }
└── exportReport({ limit: 100 })
    ├── selectRows(100)       → 73 matching rows
    ├── encodeCsv(rows)       → CSV bytes
    └── save(bytes)           → report URL
```

If the question is what reaches the output, trace the data instead of the calls:

```text
"100" → limit 100 → 73 matching rows → CSV with 73 data rows
```

## Markdown diagrams

Use a sequence diagram when message order matters and a state diagram when the question is which transitions are possible. Prefer a short trace or table for a single path or lookup.

Use a fenced `mermaid` block only where the destination renders it. Otherwise use a text sketch unless the reader asked for Mermaid source. Check the syntax against the supported version; a local preview doesn’t confirm rendering on the host.

## Change — Mark structural changes on a sketch

For new code the reader needs to copy, show a complete snippet instead of a diff. For changes to a call tree, component hierarchy, file layout or control flow, mark additions and removals on the sketch itself, keeping enough context to show ownership and order. Label it as a sketch, not a source patch.

Export flow (sketch):

```diff
 startExport
+  validateOptions
   enqueueJob

 runJob
-  validateOptions
   exportReport
```
