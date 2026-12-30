---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. For wording, a plan or a preview, stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Use the diff against this PR’s base or the supplied material. For a stack, state the review order and cover only this layer. Reuse approved wording when it still applies. When revising, preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Use [Issue links](references/issue-links.md) for known issues. Return intended closures, proof and any missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

Follow the requested format or project template. Fit the explanation and proof to it. Otherwise use the headings below, omitting unnecessary headings for trivial changes.

## Summary

Use `distill` to identify the problem or goal, the decision and who sees a difference. Lead with that, not the ticket, review order or a list of edits. A reviewer should understand what changes and why it matters without opening the issue or diff.

Choose the smallest view that makes the decision clear. Use `explain` for a focused diff of a caller, a tree showing where responsibility moved or a trace of one input. Use `visualize` for a diagram when the host supports it. Plain prose is enough when it shows the change just as clearly.

For example, a sketch can show why invalid requests no longer enter a queue:

```diff
- submit → enqueue → worker validates
+ submit → validate → enqueue → worker
```

## Verification

Pair each material claim with an observed result. Compare the same case before and after when possible. For the queue example: “Same invalid request. Before: 202 and a failed job. After: 400 and no job.” Use actual observations, not the sketch or a list of passing checks. Identify failures and gaps.

Choose proof by what users experience, even for logic-only changes. If a UI interaction lacks current proof, record it or take ordered screenshots when recording is unavailable. For example, show what happens to unsaved input during a background refresh.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
