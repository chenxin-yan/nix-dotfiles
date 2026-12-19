---
name: babysit-pr
description: Use when the user wants to get an existing PR or stack ready for human review across CI and bot review rounds, not for a one-time status check.
---

# Babysit a PR

Get each PR ready for human review. Keep going until all applicable CI passes, all expected review bots finish and their feedback is addressed. Leave human comments to the user. Don’t wait for human reviews or approvals. Never merge.

An explicit request to babysit approves verified, in-scope fixes, commits and non-force pushes to the named PR branches for this run. Watch-only requests and helper calls don’t. Respect narrower limits. Get separate approval for history rewrites, replies, thread resolutions or scope changes.

## Work through each round

Check heads, bases and conflicts. Skip completed work.

1. **CI:** For unexplained failures, use `diagnose` to distinguish code defects from infrastructure issues. Use `implement` for confirmed code defects.
2. **Bots:** Check which reviews this revision should trigger, including bots outside CI. Confirm each finished; silence isn’t proof. Reread reviews, comments and threads afterward. Use `address-feedback` only to assess bot comments and make verified local fixes within scope. Leave disputed concerns open without delaying unrelated fixes.
3. **Updates:** Commit only verified fixes. Use `update-branch` to sync within the approved limits. Confirm fixes on the PR. If you can’t push, explain that remote CI can’t test local edits. Repeat for affected PRs and dependents whenever a head or base changes.

Wait for notifications or check at intervals. Stop at agreed limits, repeated failures without new evidence or when an overdue check or bot shows no progress. Report what would let you resume. Recheck revisions, conflicts, CI and bot feedback together before declaring readiness.

## Report

By default, use these `##` headings in order and omit empty Feedback and Blockers sections:

- **PR status:** Links, revisions, readiness and monitoring status. Include known approvals and open thread counts.
- **Checks:** CI and bot results. Pending, stale or unknown results aren’t passes.
- **Feedback:** Bot concerns handled or outstanding. Flag human comments separately.
- **Blockers:** Only what prevents human review, not what prevents merging.
- **Next action:** Who acts next and where to resume if monitoring stops.
