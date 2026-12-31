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

Lead with the problem or goal, the decision and who is affected. Don’t open with a ticket, review order or list of edits.

If a sentence or two shows the whole change and why it matters, use that. Otherwise, read `explain` before drafting and put the comparison or example beside the point it explains. For refactors, state what stays the same. Use `visualize` only for a separate graphical artifact.

Check that a reviewer can skim the summary without opening the issue or diff.

## Verification

Use `verify` to pair each material claim with an observed result, even when proof wasn’t requested. Reuse evidence when the revision and conditions match. If the summary already shows the observed result, add how you checked it rather than repeating it. An illustration or a list of passing checks doesn’t prove behavior. Identify failures and gaps.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
