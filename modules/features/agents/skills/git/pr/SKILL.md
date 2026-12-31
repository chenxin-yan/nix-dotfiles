---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. For wording, a plan or a preview, stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Before drafting or revising any PR summary or description, always read and use `explain` to choose the smallest clear way to show the change. Use the diff against this PR’s base or the supplied material.

For a stack, state the review order and cover only this layer. Reuse approved wording when it still applies. When revising, preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Use [Issue links](references/issue-links.md) for known issues. Return intended closures, proof and any missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

Follow the requested format or project template. Fit the explanation and proof to it. Otherwise use the headings below, omitting unnecessary headings for trivial changes.

## Summary

Open with one or two sentences on what changed, why and who is affected. Then show the change using the representation you chose with `explain`. For a small change, an inline comparison can be enough. For refactors, state what stays the same.

A reviewer should see the difference without opening the issue or reconstructing it from a list of edits. Use `visualize` only for a separate graphical artifact.

## Verification

Use `verify` to pair each material claim with an observed result, even when proof wasn’t requested. Reuse evidence when the revision and conditions match. If the summary already shows the observed result, add how you checked it rather than repeating it. An illustration or a list of passing checks doesn’t prove behavior. Identify failures and gaps.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
