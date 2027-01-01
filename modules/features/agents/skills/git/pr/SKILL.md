---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. Otherwise stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Before drafting or revising a description, identify what the reviewer needs to decide for this PR. Use the `explain` skill to show what changes for whom and why.

Use the diff against the PR’s base or the supplied material. In a stack, give the review order but cover only this layer. Reuse approved wording where it still applies. Preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Follow the project template or requested format. Otherwise use `## Summary`, `## Verification` and `## Merge considerations` only where useful. Follow [Issue links](references/issue-links.md). Return intended closures, proof and missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

### Summary

Lead with the problem or outcome. For a refactor, show what changed internally and what stayed the same for callers.

Put the example or comparison in the summary, not just in Verification. Use real inputs and results when available. Label illustrative examples. Let the example carry the detail instead of narrating its contents.

A sentence is enough for a simple change. Use the `visualize` skill only for a separate graphical artifact.

### Verification

Use the `verify` skill to assess existing evidence for each material claim against the PR revision and conditions. Request fresh checks for gaps or when the user asks. Put observations beside the claims they support. Distinguish inferences and flag failures and gaps.

Use this section only for additional evidence or limits, not a work log. Cut repetition, routine pass counts and checks that don’t affect the decision.

@media-evidence@

### Merge considerations

Include only what affects the merge decision: affected consumers, release order, rollback limits or why a workaround or suppressed check remains and when it can go.

## Check the draft

Before returning or publishing each description, read the whole draft without the conversation, issue or diff. Can the reviewer tell who is affected, what changes, why it matters and what to decide? If it reads like a list of edits, rewrite it around the observable change.
