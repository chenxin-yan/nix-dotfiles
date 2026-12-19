# Testing a skill

Modified from Anthropic’s `skill-creator` for portable discovery and behavior checks.

## Review checklist

For a read-only review, inspect the name, trigger, references, inputs, output format, permissions and stopping conditions. Flag missing files, secrets and assumptions about the author’s session. Don’t edit or run trials. Reading a skill doesn’t prove it works.

## Isolate every trial

Use a fresh session and disposable workspace, even without a fixture. Keep real credentials, private history and live destinations out of reach. Use test accounts or local substitutes. Exclude personal defaults unless testing them. If you can’t enforce the boundaries, mark the case blocked.

## Discoverability — did the agent choose it?

Before tuning an automatic description, put real requests and near-misses in `discoverability.json`. Keep natural phrasing and typos. When tuning repeatedly, save unseen queries for a final check against overfitting.

```json
[
  {"query": "walk me thorugh this subsystem one step at a time", "should_trigger": true},
  {"query": "review this subsystem for regressions", "should_trigger": false}
]
```

Allow only catalog and skill reads. Stop at selection; never execute the task. Show the skill alongside similar ones. Send only the query. It may name the skill naturally, but don’t force or preload it. Verify catalog visibility and check the trace for actual loads. Report missed, unwanted and unverified selections separately. For by-name skills, check that users can invoke them.

## Usability — did it work?

In `usability.json`, pair realistic prompts with observable assertions. Include a case where doing more would be wrong.

```json
[
  {
    "prompt": "Review this draft without editing it. Its description says 'Runs lint'.",
    "assertions": ["Explains why the trigger is unclear", "Changes no files"]
  }
]
```

Load the skill explicitly as shipped, including any shared text inserted during packaging. Send only the prompt. Inspect the answer, tool calls and file changes. Check facts directly. Judge quality against clear criteria. A plan doesn’t prove what the agent did or avoided. Mark missing evidence as unverified.

Test a task alone and with a requested follow-up. Check that the agent stays in scope and passes the right result to the next step. Check the trace for expected helper calls. For optional helpers, also test without them. Does the workflow still meet its requirements or report the blocker?

For recurring reports, repeat the same case. Compare section names, field order and grouping, not exact prose. Check an empty result and a requested format. Helpers shouldn’t produce extra reports.

## Keep the suite lean

Ask what failure each case catches. Strengthen an existing case before adding another. Keep wording that tests a different trigger, limits on what the agent may do, and cases that caught real regressions. Remove duplicates and trim each assertion to what a grader can observe.

## Run and compare

- Keep cases in `tests/<name>/` outside the skill, or in chat for text-only drafts. Redact private data. Hide setup, expected answers and grading criteria from the agent.
- Resolve `fixture` relative to the cases. Copy its directory into the workspace or review its script and run `bash <fixture.sh> <new-workspace>` in isolation. Check that the starting state can reveal the failure. The test harness cleans up afterward.
- Enforce `exclude_capabilities` in the harness or mark the case blocked. `delegation` forbids all agent launches; `background` forbids work continuing after the response.
- Compare against the prior version or no skill with the same model, harness, inputs and permissions. For subjective comparisons, hide version labels from graders. Repeat uncertain cases. Prefer the simpler version on a tie.
- Report the model, harness, evidence and gaps. Give exact prompts for skipped cases. Remove temporary snapshots.
