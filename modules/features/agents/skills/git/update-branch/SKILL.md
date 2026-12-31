---
name: update-branch
description: Use when the user wants to bring a branch up to date with its base, sync local and remote branches or restack dependent branches.
---

# Update a branch

Bring each requested branch up to date with its base and leave its local and remote tips identical.

A direct request to update or restack approves pushing those branches, including necessary lease-protected rewrites, not bypassing branch protection. Honor plan-only, local-only and no-push limits. As a helper, use only the caller’s approvals.

1. **Check live state.** Confirm the checkout, base, parents and push destinations. Record the local and live remote tips before changing anything. Check for unfinished operations, local edits and remote-only commits. Resolve uncertainty first.
2. **Preserve work.** Preserve local edits and remote-only work. Keep a way back to the original tips. Check who depends on the history. Prevent automatic ref updates from moving unrelated branches.
3. **Update parents first.** Follow the project’s merge or rebase policy. Bring each layer’s changes forward once from its original base. Resolve conflicts using both sides’ intended behavior. If a decision is needed, explain the conflict and where to resume.
4. **Verify and sync.** Compare patches and check the working tree. When history or conflicts change, use `verify` to check affected behavior. Push only outstanding updates, parents first. For rewrites, pin `--force-with-lease=<ref>:<verified-sha>` to each remote tip recorded in step 1. Never use plain force. If a remote tip moves unexpectedly, stop and inspect the new work. Don’t refresh the lease and retry.

Recheck the live remote against each local tip, even for branches already current with their base. Report mismatches and skipped or blocked updates. For stacks, default to one line each: `branch: old tip → new tip; remote status`.
