---
name: pr
description: Use when writing or revising a PR title, summary or description, opening a pull request or splitting changes into a PR stack. Skip reviews, restacks and monitoring.
---

# Write or publish a pull request

Read [Publishing](references/publishing.md) before planning a stack, opening a PR (including a remote draft) or publishing edits. Otherwise stop locally.

**Title only:** Use the available context. Skip the description and proof steps. Return the title unless asked to publish it.

## Draft the description

Before drafting or revising each PR description, load and apply `explain`. Identify what the reviewer needs to decide for this PR.

Use the diff against the PR’s base or the supplied material. In a stack, give the review order but cover only this layer. Reuse approved wording where it still applies. Preserve valid evidence, release constraints and sections maintained by others.

Start with a short attribution before the first heading.

@attribution@

Follow the project template or requested format. Otherwise use the headings below only where useful. Follow [Issue links](references/issue-links.md). Return intended closures, proof and missing approvals with the draft. Keep private notes, sensitive data, machine paths and submission status out of the PR.

## Summary

Lead with the problem or outcome for the affected reader. Show the change in the simplest form that makes its effect clear:

- **Changed behavior:** Compare the same case before and after.
- **New capability:** Show one realistic use and its result.
- **Structural change:** Mark what changed on the relevant tree or flow.
- **Refactor:** Show what changed internally and what stayed the same for callers.

Use real inputs, outputs and measurements when available. Label illustrative examples. Put the example or comparison in the summary, not just in Verification. Let it carry the detail. Use prose for the motivation, trade-offs and consequences it cannot show.

A sentence is enough when it explains the change more clearly than a diagram or example. Use `visualize` only for a separate graphical artifact.

## Verification

Use `verify` to assess existing evidence for each material claim against the PR revision and conditions. Request fresh checks for gaps or when the user asks. Put observations beside the claims they support. Distinguish inferences and flag failures and gaps.

Use this section only for additional evidence or limits, not a work log. Cut repetition, routine pass counts and checks that don’t affect the decision.

@media-evidence@

## Merge considerations

Include only what affects the merge decision: affected consumers, release order, rollback limits or why a workaround or suppressed check remains and when it can go.

## Check the draft before returning or publishing it

Read each description as a reviewer without the conversation, issue or diff. This is a check, not a PR heading.

- Can I tell who has the problem and why it matters?
- Can I see what changes, not just which files were edited?
- Does the example or comparison, if used, demonstrate the main change?
- Is the evidence beside the claim it supports?
- Can I tell what I need to review or decide?

If the draft mainly narrates implementation work, rewrite it around the observable change.
