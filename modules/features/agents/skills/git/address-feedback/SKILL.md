---
name: address-feedback
description: Use when the user wants to triage review comments they received, fix valid issues, reply to reviewers or resolve threads on a change, PR or stack.
---

# Address feedback

Don’t edit for triage or replies alone. On a full pass, fix clear issues locally before seeking approval to commit, publish or resolve threads.

## Assess and fix

For stacks, check each PR against its base, bottom-up, then the combined change. Triage only requested PRs. Flag related threads elsewhere and ask before expanding scope.

Read all pages of review summaries, PR comments and inline threads, including every page of replies per thread. If nothing remains open, report coverage and confirmed outcomes, then stop.

Check claims and proposed fixes separately against current code, callers and requirements. Trust evidence over rank, confidence or consensus. For unverified claims, propose a check, not a promised fix.

In triage and replies, acknowledge valid points. Push back respectfully on false claims and unnecessary or harmful fixes. Show why and recommend an alternative or no change.

Before editing for a PR, confirm the checkout matches its current head. Use `implement` for fixes when available. Check the failing case and nearby boundary values that must still work, including valid values that resemble missing input. Verify affected layers. Continue independent work while decisions are pending.

## Put the breakdown before replies

By default, group feedback by PR (`## PR #<number>`) when applicable. Group bullets under `###` headings: 🔴 Blockers, 🟡 Needs a decision, 🟢 Non-blocking. Skip empty groups. Rank by impact and urgency. Link threads and group duplicates without losing comments.

For each concern:

- **Type:** Use one emoji and label regardless of priority: 🐛 Correctness, 🛡️ Safety (including security and privacy), ⚡ Performance, 🧩 Design, 🎯 Scope, 🧪 Tests, 📝 Docs, ✨ Polish or ❓ Question.
- **Action:** Fix, answer, decline, defer or seek a decision. Distinguish declined suggestions from invalid claims. Mark duplicates, prior fixes, verified local fixes and agreed deferrals clearly.
- **Why:** Briefly cite the behavior, evidence or trade-off. State what’s unverified.

After the breakdown, ask direct questions about unresolved decisions. Then show requested drafts under `## Draft replies`. For read-only requests or work limited to triage, drafts or local fixes, stop here without asking for execution approval.

## Get one approval and apply

Propose resolving settled threads after the fix is visible or the explanation delivered. Keep disputed or mixed threads open until all concerns are settled.

Under `## Plan`, show the patch, checks, proposed commits, branch updates and pushes. Highlight any rewrite of published history. Include exact replies, destinations and threads to resolve. Ask **“Approve this plan?”** once unless the plan is already approved.

After approval, take only the agreed steps, in this order:

1. Recheck remote revisions and threads. Commit approved fixes.
2. Use `update-branch` to sync affected branches within the approved plan. Confirm fixes are visible on the PRs.
3. A direct fix in this pass needs no reply. For every other closure, including prior fixes and duplicates, explain the reason inline with evidence or a follow-up. Confirm delivery.

Immediately before resolving each thread, recheck its status and latest replies. Resolve only open threads with no unsettled concerns.

Check what succeeded before retrying. Renew approval if scope, history rewrite, destination or wording changes. Report confirmed updates, replies, resolutions and remaining blockers or open items.
