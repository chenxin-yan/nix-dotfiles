---
name: open-pr
description: Use when the user wants to draft or open a pull request or PR stack, including splitting a large change into stacked PRs. Skip reviews, restacks and monitoring of existing PRs.
---

# Open a pull request or stack

For text only, stop at the drafts. Publishing requires approved destinations and either approved wording or explicit delegation. Ask once for missing approvals, including any commits and pushes.

## Choose the review shape

Use a stack when requested or when one PR would be hard to review. Honor explicit requests for a single PR. Split by purpose, keeping tests with the changes they cover. If a requested stack has no meaningful split, ask.

**Stacks are always linear.** Each branch builds on and targets the previous head, starting at the agreed base. For example, `main ← schema ← api ← ui` means the UI PR targets `api`, not `main`.

## Draft each description

Start each PR description with a short attribution before the first heading: say you’re writing on the user’s behalf and name the drafting model if known. Tag the user with their confirmed handle where mentions are supported. Use the first format the field supports: a native note callout, a blockquote, or plain text.

Use the diff against the PR’s own base or the supplied summary. For stacks, show review order and describe only this layer’s changes and evidence. Follow the requested format or project template. Otherwise use these `##` headings, omitting them for trivial changes without separate evidence:

- **Summary:** What changed and why. When clearer than prose, use `explain` for a diff or sketch, or `visualize` for a supported diagram. Flag hard-to-reverse effects. Explain why any patch, workaround or suppressed check remains and when it can go.
- **Verification:** Put the smallest convincing proof in the PR body. Compare the same case before and after when possible. Say what failed or remains unverified. Don’t claim a fix the evidence contradicts.

Reuse proof from this task if the revision and conditions still match. Use `verify` for gaps or requested fresh checks.

Embed approved visuals beside the result, not as download links. Use the destination’s supported embeds. In Markdown, use `![what happened](image-url)` for screenshots. Where video URLs render inline, put each attachment URL alone in its own paragraph. If reviewers can’t access the file, describe the observed result instead. Get approval before uploading.

Remove sensitive details and machine-specific paths. Keep private notes, missing details and submission status outside the PR.

## Publish and confirm

- Before changing anything, confirm the repository, branches, existing PRs and draft status. Stop at a wrong base. Check ancestry and the proposed diff before recommending a repair. Retargeting or rewriting published history requires explicit approval.
- Prepare branches in review order. Commit only outstanding, approved changes by layer. Preserve unrelated edits.
- Before pushing, check the commits and diff reviewers will see. Verify each layer on its own base and the combined result. Use `update-branch` for any needed sync within the same approvals.
- Work bottom-up. Recheck both remote tips and look for an existing PR before each submission. Reuse matching PRs. Set the head and base explicitly. Confirm the saved pair, state, body and embedded proof before continuing. If a write fails or times out, check what succeeded before retrying.

Return drafts or confirmed links, heads, bases and states in review order. If blocked, identify the first unfinished layer and why. Opening a non-draft PR doesn’t prove that checks or reviews passed.
