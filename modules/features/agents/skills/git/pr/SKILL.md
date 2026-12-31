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

Use `explain` to choose the smallest representation that makes the change clear. For changes to interfaces, behavior or architecture, show what changes for the caller or how the parts fit together. Put each representation beside the point it explains. Use `visualize` only for a separate graphical artifact.

## Verification

Pair each material claim with an observed result. Compare the same case before and after when possible. For example: “The same invalid request used to return 202 and enqueue a job. Now it returns 400 and creates no job.” An illustration or a list of passing checks doesn’t prove the behavior. Identify failures and gaps.

Choose proof by what users experience, even for logic-only changes—for example, what happens to unsaved input during a background refresh. Prepare proof as part of the draft, even when the user hasn’t asked for it. Follow “Show the proof” in `verify`. Reuse evidence from this task when the revision and conditions match, and use `verify` for gaps or requested fresh checks within the user’s limits.

@media-evidence@

## Merge considerations

Omit this section unless it affects a reviewer’s decision. Name affected consumers, release order or limits on rollback. Explain why any workaround or suppressed check remains and when it can go.
