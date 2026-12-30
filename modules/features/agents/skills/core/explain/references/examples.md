# Explanation examples

Use names and values from the actual case. Label invented examples like these as illustrations.

## Structure — Which component applies the default limit?

Direct exports return no rows. Background exports can return up to 100. Both use the same parser and exporter.

```text
cli.ts parses --limit 0 as the number 0
├── Direct     → export.ts receives 0
└── Background → jobs.ts stores 0
                 └── worker.ts reads 0 → export.ts receives 100
```

The parser and queue preserve zero. Only the worker applies a default: `job.limit || 100` treats zero as false. With `--limit 1`, both paths pass 1.

## Flow — What happens to my input?

```text
run(["--limit", "100"])
├── parseOptions()            → { limit: 100 }
└── exportReport({ limit: 100 })
    ├── selectRows(100)       → 73 matching rows
    ├── encodeCsv(rows)       → CSV bytes
    └── save(bytes)           → report URL
```

The parser turns `"100"` into a number. The limit caps the result; it doesn’t guarantee 100 rows.

If the question is what reaches the file, trace the data instead of the calls:

```text
"100" → limit 100 → 73 matching rows → CSV with 73 data rows
```

## Decision — How does `export.ts` apply the limit?

```text
if limit is missing: use the default
if limit is zero:   return no rows
otherwise:          take up to limit matching rows
```

## Decision — Can I cancel an export?

| Current state | Event | Next state | Result |
| ------------- | ---------------- | ---------- | ----------------------- |
| Queued        | Cancel           | Canceled   | Skip the job            |
| Running       | Cancel           | Canceled   | Suppress publication    |
| Canceled      | Worker finishes  | Canceled   | Ignore the late result  |
| Complete      | Cancel           | Complete   | Keep the published file |

Cancellation prevents publication. It doesn’t delete a file that’s already available.

## Markdown diagrams

Use a sequence diagram when message order matters and a state diagram when the question is which transitions are possible. Prefer a short trace or table for a single path or lookup.

Use a fenced `mermaid` block where the destination renders it. Otherwise use a text sketch unless the reader asked for Mermaid source. Check the syntax against the supported version. A local preview doesn’t confirm rendering on the host.

These illustrations answer different questions about the same export. Choose the one the reader needs.

**Why didn’t the file appear?** A sequence shows that cancellation reached the service before the result.

```mermaid
sequenceDiagram
    Client->>Service: Cancel export
    Service-->>Client: Canceled
    Worker->>Service: Deliver file
    Note over Service: Discard late result
```

**When can I cancel?** A state diagram shows the alternatives. A completed export cannot transition to canceled.

```mermaid
stateDiagram-v2
    Queued --> Running: Start
    Queued --> Canceled: Cancel
    Running --> Canceled: Cancel
    Running --> Complete: Publish
```

## Change — What do I need to edit?

```diff
- const url = await exportReport(100);
+ const url = await exportReport({ limit: 100 });
```

Only the argument changed. The caller still gets a URL. For new code the reader needs to copy, show a complete snippet instead of a diff.

## Change — Where does validation happen now?

For changes to a call tree, component hierarchy, file layout or control flow, mark additions and removals on the sketch itself. Keep enough context to show ownership and order. Label it as a sketch, not a source patch.

Export flow (sketch):

```diff
 startExport
+  validateOptions
   enqueueJob

 runJob
-  validateOptions
   exportReport
```

The caller now learns about invalid options immediately. Previously the request entered the queue and the worker rejected it.

## Comparison — What does each option give me?

| For the same 100-row limit | Direct export                        | Background export                      |
| -------------------------- | ------------------------------------ | -------------------------------------- |
| Call                       | `await exportReport({ limit: 100 })` | `await startExport({ limit: 100 })`    |
| First result               | Report URL                           | Job ID                                 |
| If saving fails            | The call rejects                     | The accepted job later reports failure |

A job ID confirms the request was accepted, not that the file exists.
