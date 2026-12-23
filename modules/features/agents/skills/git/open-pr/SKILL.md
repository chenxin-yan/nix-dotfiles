---
name: open-pr
description: Use when the user wants to draft or open a pull request or PR stack, including splitting a large change into stacked PRs. Skip reviews, restacks and monitoring of existing PRs.
---

# Open a pull request or stack

For text only, stop at the drafts. Publish only to approved destinations with approved or explicitly delegated wording. Ask once for missing approvals, including commits and pushes.

## Choose the review shape

Use a stack when requested or when one PR would be hard to review. Honor explicit requests for a single PR. Split by purpose, keeping tests with the changes they cover. If a requested stack has no meaningful split, ask.

**Stacks are always linear.** Each branch builds on and targets the previous head, starting at the agreed base. For example, `main ← schema ← api ← ui` means the UI PR targets `api`, not `main`.

## Draft each description

Start each PR description with a short attribution before the first heading.

@attribution@

Use the diff against the PR’s own base or the supplied summary. For stacks, show review order and describe only this layer’s changes and evidence. Follow the requested format or project template. Otherwise use these `##` headings, omitting them for trivial changes without separate evidence:

- **Summary:** Lead with the problem or goal. Explain the approach and what changes for the people or systems affected, not which files changed. A reviewer should understand the PR and why it matters from this prose alone, without the issue, diff or verification.
  - When a change in structure or behavior is easier to see, use `explain` for a focused diff or text sketch. Use `visualize` for a supported graphical diagram. Put the visual beside the point it clarifies.
  - Flag hard-to-reverse effects. Explain why any patch, workaround or suppressed check remains and when it can go.
- **Verification:** Put the smallest convincing proof in the PR body. Compare the same case before and after when possible. Say what failed or remains unverified. Don’t claim a fix the evidence contradicts.

Reuse proof from this task if the revision and conditions still match. Use `verify` for gaps or requested fresh checks.

@media-evidence@

For linked or known issues, read [Issue links](references/issue-links.md) when drafting or checking a PR.

Remove sensitive details and machine-specific paths. Keep private notes, missing details and submission status outside the PR.

## Publish and confirm

- Confirm the repository, branches, existing PRs and draft status before making changes. Stop on a branch or PR base mismatch. Check ancestry and the proposed diff before recommending a repair. Retargeting or rewriting published history requires explicit approval.
- Prepare branches in review order. Commit only outstanding, approved changes by layer. Preserve unrelated edits.
- Before pushing, check the commits and diff reviewers will see. Verify each layer on its own base and the combined result. Use `update-branch` for any needed sync within the same approvals.
- Work bottom-up. Before each submission, recheck the remote head and base tips. Look for and reuse matching PRs. Set the head and base explicitly. Confirm the saved head, base, state and body. After a failure or timeout, check what succeeded before retrying.

Return drafts or confirmed links, heads, bases and states in review order, plus any closing-issue mismatches or inactive links. If blocked, identify the first unfinished layer and why. Opening a non-draft PR doesn’t prove that checks or reviews passed.
