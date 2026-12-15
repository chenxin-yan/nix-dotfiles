# Explanation examples

These examples use a fictional CSV export tool. Pick the view that answers the reader’s question, not the whole set. Use names and values from the actual case. Label invented examples as illustrations.

## Structure — Who owns what?

```text
src/
├── cli.ts       Parses command-line options
├── export.ts    Decides which rows to include
├── csv.ts       Encodes rows as CSV
└── storage.ts   Saves the file and returns its URL
```

To change which rows qualify, edit `export.ts`. To change how a comma inside a field is escaped, edit `csv.ts`.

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

If the question is about a decision, isolate the branch instead:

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

Only the argument changed. The caller still gets a URL.

## Comparison — What does each option give me?

| For the same 100-row limit | Direct export | Background export |
| --- | --- | --- |
| Call | `await exportReport({ limit: 100 })` | `await startExport({ limit: 100 })` |
| First result | Report URL | Job ID |
| If saving fails | The call rejects | The accepted job later reports failure |

A job ID confirms the request was accepted, not that the file exists.
