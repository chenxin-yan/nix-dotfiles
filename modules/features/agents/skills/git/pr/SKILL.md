---
name: pr
description: Use when writing or revising a pull request title, summary or description, including an existing PR. For publication, use open-pr. Skip reviewer feedback.
---

# Write a pull request

Return a draft, not a published change. Use the diff against this PR’s base or the supplied material. For a stack, state the review order and cover only this layer. When revising, preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Use [Issue links](references/issue-links.md) for known issues. Return intended closures, proof and any missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

Follow the requested format or project template. Otherwise use the headings below. Omit unnecessary headings for trivial changes.

## Summary

Use `distill` to identify the problem or goal, the decision and who sees a difference. Lead with that, not the ticket, review order or a list of edits. A reviewer should understand why the change matters from the summary alone.

Choose the smallest view that makes the decision clear. Use `explain` for a focused diff of a caller, a tree showing where responsibility moved or a trace of one input. Use `visualize` for a diagram when the host supports it. Plain prose is enough when it shows the change just as clearly.

For example, a sketch can show why invalid requests no longer enter a queue:

```diff
- submit → enqueue → worker validates
+ submit → validate → enqueue → worker
```

## Verification

Pair each material claim with an observed result. Compare the same case before and after when possible. For the queue example: “Same invalid request. Before: 202 and a failed job. After: 400 and no job.” Use actual observations, not the sketch or a list of passing checks. Identify failures and gaps.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
