# Plan a stack or publish a PR

## Scope and approvals

- **Open a PR or stack:** A direct request authorizes the title, description, in-scope commits, non-force pushes and publication at a clear destination. “Open a draft PR” means a remote draft.
- **Edit a PR:** Reread the current title and body. Confirm the destination. Get approval for final wording unless explicitly delegated. Change only the agreed text, not the branch.
- **Media uploads** need separate approval.

Respect narrower limits. Helpers inherit the caller’s permissions. Ask once for missing decisions or approvals, never for those already given.

## Choose the review shape

Honor a request for one PR. Use a stack when requested or when one PR would be hard to review. Split by purpose, keeping tests with the changes they cover.

Use a linear stack: in `main ← schema ← api ← ui`, each branch builds on and targets the one to its left. Ask if a requested stack has no meaningful split. For a plan or preview, stop before changing branches or publishing.

## Publish and confirm

1. Confirm repository, branches, existing PRs and draft status. On a branch or base mismatch, stop and inspect ancestry and diff. Get explicit approval before retargeting or rewriting published history.
2. For new PRs, commit only approved changes in review order. Preserve unrelated edits. Use the `update-branch` skill to sync branches only as needed within the approved scope. Before pushing, check the commits and diff reviewers will see. Verify each layer against its base and the combined result.
3. Check the proof for each PR. Reuse valid embeds.
   - If you can upload new visual proof and the user hasn’t decided, show the redacted media with the draft. Ask whether to upload or publish without it. **Wait for the answer before uploading or publishing the PR.**
   - If the user declines or you can’t capture or share the media, describe the result or gap in the PR. Tell the user why you omitted the media.
4. Publish bottom-up. Recheck remote head and base tips before each submission. Reuse matching PRs. Set head and base explicitly. Check what succeeded before retrying a failure or timeout.
5. Confirm saved head, base, state, title, body, rendered diagrams and media, and [issue closures](issue-links.md). Flag unverified results.

Return links, heads, bases and states in review order. Flag inactive or mismatched issue links. If blocked, identify the first unfinished layer and why. Opening a PR doesn’t prove checks or reviews passed.
