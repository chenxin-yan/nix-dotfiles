# Plan a stack or publish a PR

## Scope and approvals

- **Open a PR or stack:** A direct request authorizes the title, description and publication at a clear destination, including necessary in-scope commits and non-force pushes. “Open a draft PR” creates a remote draft.
- **Edit an existing PR:** Confirm the destination and get approval for the final wording unless explicitly delegated. Reread the current title and body and change only the agreed text. A wording edit requires no branch changes or pushes.
- **Upload media:** Neither request authorizes media uploads.

Respect narrower limits. As a helper, use only the caller’s approvals. Ask once for missing decisions or approvals. Don’t ask again for those already given.

## Choose the review shape

Use a stack when requested or when one PR would be hard to review. Honor an explicit request for one PR. Split by purpose, keeping tests with the changes they cover. If a requested stack has no meaningful split, ask.

Stacks are linear. Each branch builds on and targets the previous head, starting at the agreed base. In `main ← schema ← api ← ui`, the UI PR targets `api`, not `main`.

For a plan or preview, stop before changing branches or publishing.

## Publish and confirm

1. Confirm the repository, branches, existing PRs and draft status. Stop on a branch or base mismatch. Check ancestry and the proposed diff before recommending a repair. Retargeting or rewriting published history requires explicit approval.
2. For new PRs, prepare branches in review order. Commit only approved changes by layer. Preserve unrelated edits. Before pushing, check the commits and diff reviewers will see. Verify each layer on its own base and the combined result. Use `update-branch` for any needed sync within the same approvals.
3. Check each description against its proof. Reuse valid embeds.
   - If you can upload new visual proof and the user hasn’t already approved or declined, show the redacted media with the draft. Ask whether to upload it or publish without it. **Wait for the answer before uploading or publishing the PR.**
   - If the user declines or you can’t capture or share the media, describe the observed result or gap in the PR. Tell the user why you omitted the media.
4. Work bottom-up. Recheck remote head and base tips before each submission. Reuse matching PRs. Set the head and base explicitly on creation. After a failure or timeout, check what succeeded before retrying.
5. Confirm the saved head, base, state, title and body. Check that diagrams, images and videos render and verify [issue closures](issue-links.md). Flag anything you can’t confirm.

Return links, heads, bases and states in review order, plus any inactive or mismatched issue links. If blocked, identify the first unfinished layer and why. Opening a PR doesn’t prove that checks or reviews passed.
