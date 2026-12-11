---
name: fix-pr-review-comments
description: Triage GitHub PR feedback, fix verified issues and resolve addressed threads with approval.
---

# Triage PR feedback

## Collect feedback per PR

1. Use `gh pr view [PR] --json number,url,headRefName,headRefOid,reviews,comments`.
   If no PR is specified and the current one isn't an obvious match, ask.
   Fetch and check `git status`. Verify the checkout matches `headRefOid`
   before evaluating feedback. Preserve local work.
2. Collect review bodies, general comments and inline feedback. Paginate
   `reviewThreads` **and each thread's comments** with `gh api graphql`.
   Map inline URLs to thread IDs, `isResolved` and `viewerCanResolve`.
   Only inline threads can be resolved.
3. Skip resolved threads, obsolete lines, approvals without feedback and
   your own comments. If reviews are absent or stale, poll in the background
   when possible. Deduplicate actionable items and give each a stable number.

## Verify before editing

Read the surrounding implementation, callers, types and tests. Check the
claim and proposed fix separately against edge cases and invariants.
Assign every item a verdict before changing code:

- **Valid** — fix the confirmed issue.
- **Valid, different fix** — address the cause and explain why the suggestion fails.
- **Unclear** — state the missing context or conflict with user or repo rules.
- **Invalid** — cite the contradicting code at `file:line`.
- **Nit** — apply only trivial changes consistent with local style.

For triage only, report proposed actions without editing. Otherwise group
related fixes, keep changes narrow and run relevant typechecks, lint and tests.

## Report and resolve

Give each PR its own table: number, comment link or location, claim, verdict
and action (including no change). Include check results, open questions
and whether fixes are committed or pushed.

List eligible threads by item number. Include a thread only if every issue
is addressed and relevant checks passed. If any qualify, ask:
“Approve these fixes and resolve their GitHub review threads?” Approval
covers resolution even for local fixes. Committing, pushing and posting
replies each require separate instructions.

On approval, re-fetch only approved threads. Skip resolved threads; leave
new unaddressed feedback open. Where `viewerCanResolve` is true, call
`resolveReviewThread` with the **thread ID**, not a comment ID. Confirm
`isResolved: true` in the response. Report resolved items and why others
remain open, including permission and API failures.
