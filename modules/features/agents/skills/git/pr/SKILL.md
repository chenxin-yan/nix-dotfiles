---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. For wording, a plan or a preview, stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Before drafting or revising a PR summary or description, use `explain` to choose the smallest clear way to show the change. Use the diff against this PR’s base or the supplied material.

For a stack, state the review order and cover only this layer. Reuse approved wording when it still applies. When revising, preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Use [Issue links](references/issue-links.md) for known issues. Return intended closures, proof and any missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

Follow the requested format or project template. Fit the explanation and proof to it. Otherwise use only the headings below that add information.

## Summary

Lead with what changes for whom and why it matters. Show the same case before and after, or one use and its result for something new. For refactors, show what changed internally and what stays the same for callers.

Use the form you chose with `explain` to make each decision clear without opening the issue or diff. Show each difference once. A short inline comparison can be enough. Leave the inventory of edits to the diff. Use `visualize` only for a separate graphical artifact.

## Verification

Use `verify` to pair each material claim with an observed result, even when proof wasn’t requested. Reuse evidence when the revision and conditions match.

Put the smallest convincing proof beside the claim. Report failures, gaps and conditions that affect the result. Leave routine pass counts and test logs out of the PR. Omit this section when it would only repeat what the summary already shows.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
