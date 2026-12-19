# Explanation examples

Use names and values from the actual case. Label invented examples like these as illustrations.

## Structure — Where does `--limit 0` become 100?

Direct exports return no rows. Background exports can return up to 100. Both use the same parser and exporter.

```text
cli.ts parses --limit 0 as the number 0
├── Direct     → export.ts receives 0
└── Background → jobs.ts stores 0
                 └── worker.ts reads 0 → export.ts receives 100
```

The queue preserves zero. The worker replaces it with 100 because `job.limit || 100` treats zero as false. With `--limit 1`, both paths pass 1.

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

To explain how `export.ts` uses the limit it receives, isolate the decision:

```text
if limit is missing: use the default
if limit is zero:   return no rows
otherwise:          take up to limit matching rows
```

## Change — What do I need to edit?

```diff
- const url = await exportReport(100);
+ const url = await exportReport({ limit: 100 });
```

Only the argument changed. The caller still gets a URL. For new code the reader needs to copy, show a complete snippet instead of a diff.

## Comparison — What does each option give me?

| For the same 100-row limit | Direct export                        | Background export                      |
| -------------------------- | ------------------------------------ | -------------------------------------- |
| Call                       | `await exportReport({ limit: 100 })` | `await startExport({ limit: 100 })`    |
| First result               | Report URL                           | Job ID                                 |
| If saving fails            | The call rejects                     | The accepted job later reports failure |

A job ID confirms the request was accepted, not that the file exists.
