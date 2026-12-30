---
name: open-pr
description: Use when the user wants to open a PR (including a remote draft), split changes into a stack or publish an updated description. For wording alone use pr. Skip reviews, restacks and monitoring.
---

# Publish a pull request or stack

A direct request to open a PR or stack authorizes its title, description and publication at a clear destination, including necessary in-scope commits and non-force pushes. “Open a draft PR” creates a remote draft. For text or a preview, stop locally.

Respect narrower limits. As a helper, use only the caller’s approvals. Ask once if scope, ownership or destination is unclear or an approval is missing. Otherwise proceed.

## Choose the review shape

Use a stack when requested or when one PR would be hard to review. Honor explicit requests for a single PR. Split by purpose, keeping tests with the changes they cover. If a requested stack has no meaningful split, ask.

**Stacks are always linear.** Each branch builds on and targets the previous head, starting at the agreed base. For example, `main ← schema ← api ← ui` means the UI PR targets `api`, not `main`.

## Check the draft before publishing

Use `pr` for each description, including revisions. Give it the base, changes, evidence and any existing body. Check each material claim against the proof in the draft. If proof is missing, obtain it within scope or state the gap instead of claiming success.

Require media for changes to appearance or user interactions, even if only the underlying logic changed. For example, show what happens to unsaved input during a background refresh.

- Reuse valid embeds. For new media, show the redacted recording or screenshots with the draft. If upload approval is missing, ask and wait before publishing. Approval to open a PR does not cover uploads.
- If the user declines or you cannot capture or share media, describe the observed result or gap in the PR. Tell the user why you omitted the media.

## Publish and confirm

- Confirm the repository, branches, existing PRs and draft status before making changes. Stop on a branch or PR base mismatch. Check ancestry and the proposed diff before recommending a repair. Retargeting or rewriting published history requires explicit approval.
- For a description-only update, check the destination and wording against the approvals, recheck the current body and edit only the agreed text. Skip branch preparation and pushes.
- Prepare new branches in review order. Commit only outstanding, approved changes by layer. Preserve unrelated edits.
- Before pushing, check the commits and diff reviewers will see. Verify each layer on its own base and the combined result. Use `update-branch` for any needed sync within the same approvals.
- Work bottom-up. Before each submission, recheck the remote head and base tips. Reuse matching PRs. Set the head and base explicitly on creation. Confirm the saved head, base, state, body, media and intended issue closures. After a failure or timeout, check what succeeded before retrying.

Return drafts or confirmed links, heads, bases and states in review order, plus any closing-issue mismatches or inactive links. If blocked, identify the first unfinished layer and why. Opening a non-draft PR doesn’t prove that checks or reviews passed.
