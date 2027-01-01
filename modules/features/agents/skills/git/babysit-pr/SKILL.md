---
name: babysit-pr
description: Use when the user wants to get an existing PR or stack ready for human review across CI and bot review rounds, not for a one-time status check.
---

# Babysit a PR

Stop when each PR is ready for human review or blocked.

An explicit babysitting request authorizes verified in-scope fixes, commits and non-force pushes on the named PRs for this run. For bot-only threads, it delegates reply wording and authorizes posting and resolution. Ask before changing scope or rewriting history.

Watch-only requests are read-only. As a helper, use only the caller’s approvals. Respect narrower limits.

## Work through each round

Check heads, bases and conflicts. Skip completed work.

1. **CI:** For unexplained failures, load the `diagnose` skill to distinguish code defects from infrastructure issues. For confirmed code defects, load the `implement` skill.
2. **Reviews:** Confirm every expected bot finished on this revision, including bots outside CI. Silence isn’t proof. Load the `address-feedback` skill to assess bot findings, make warranted local fixes within approved limits and draft replies to human reviewers. Judge impact independently of bot labels or approval. Don’t start another round solely for optional suggestions.
3. **Updates:** Before committing a verified fix, check that the full patch, including changes to dependent PRs, is still worth the benefit. If not, pause that fix and explain the trade-off. Load the `update-branch` skill to sync within the approved limits. If you can’t push, explain that remote CI can’t test local edits.
4. **Follow-up:** Within approved limits, load the `address-feedback` skill to explain justified declines and close settled bot-only threads, even when no code changed.

Wait for notifications or check at intervals. Repeat for affected PRs and dependents when a head or base changes. Pause at agreed limits, on repeated failures without new evidence or when an overdue check or bot stalls. If successive rounds raise increasingly marginal cases and the scope is unclear, ask the user before making more changes.

Recheck the current heads and bases. A PR is ready when there are no conflicts, all applicable CI passed, all expected bots finished and all bot-only feedback has been assessed and settled, with no bot-only threads open. Report justified declines and agreed deferrals as outcomes, not blockers.

## Report

By default, use these `##` headings in order and omit empty Feedback and Blockers sections:

- **PR status:** Links, revisions, readiness and monitoring status. Include known approvals and open thread counts.
- **Checks:** CI and bot results. Pending, stale or unknown results aren’t passes.
- **Feedback:** Bot outcomes and why any bot-only threads remain open. Show human feedback with suggested replies separately.
- **Blockers:** Only what prevents human review.
- **Next action:** Who acts next and where to resume if monitoring stops.
