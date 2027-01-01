---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. Otherwise stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Use the diff against the PR’s base or the supplied material. In a stack, give the review order but cover only this layer. Reuse approved wording where it still applies. Preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Follow the project template or requested format. Otherwise use the headings below only where useful. Follow [Issue links](references/issue-links.md). Return intended closures, proof and missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

## Summary

Before drafting or revising, ask what the reviewer needs to decide. Use `explain` to show what changes for whom and why. Compare the same case before and after. For something new, show one use and its result. For refactors, show what changed internally and what stayed the same for callers.

A short comparison can be the whole summary. Let the example or visual carry the detail instead of narrating its contents. Use `visualize` only for a separate graphical artifact.

## Verification

Use `verify` to assess existing evidence for each material claim against the PR revision and conditions. Request fresh checks for gaps or when the user asks. Put observations beside the claims they support. Distinguish inferences and flag failures and gaps.

Reread the draft without the issue or diff. Cut repetition, routine pass counts and checks that don’t affect the decision. Use this section only for additional evidence or limits, not a work log.

@media-evidence@

## Merge considerations

Include only what affects the merge decision: affected consumers, release order, rollback limits or why a workaround or suppressed check remains and when it can go.
