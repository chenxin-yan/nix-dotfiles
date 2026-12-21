---
name: address-feedback
description: Use when the user wants to triage review comments they received, fix valid issues, reply to reviewers or resolve threads on a change, PR or stack.
---

# Address feedback

For triage or replies alone, don’t edit code. On a full pass, decide what warrants a fix before editing locally. As a helper, stay within the caller’s scope and approvals. Return findings and drafts for its report.

When a human reviewer starts or joins a thread, **draft a reply for the user**. Post or resolve only if the user explicitly requests that action.

## Assess and fix

For stacks, check each PR against its base, bottom-up, then the combined change. Triage only requested PRs. Flag related threads elsewhere and ask before expanding scope.

Read every page of reviews, PR comments, threads and replies. If nothing remains open, report coverage and confirmed outcomes, then stop.

Check claims and proposed fixes separately against current code, callers and requirements. Trust evidence over rank, confidence or consensus. For unverified claims, propose a check, not a promised fix.

Even a confirmed, in-scope issue may not be worth fixing now. Before editing, compare leaving it alone with the smallest effective fix. Who is likely to hit it, and what would they lose? Weigh that harm against new complexity, maintenance and regression risk. If unsupported input causes a wrong result, consider rejecting it rather than adding support.

Reassess if the fix spreads to more callers or needs new abstractions or exceptions. If the cost outweighs the benefit, stop and recommend deferral. If that would leave a requirement or safeguard unmet, flag it for a decision rather than treating it as settled.

Acknowledge valid points even when you decline the suggestion. Explain the trade-off and offer a narrower alternative when useful. Ask before expanding the contract.

Before editing, match the checkout to the PR head. Use `implement` for fixes. Check the failure and nearby valid inputs, including values that resemble missing data. Verify affected layers. Continue independent work while decisions are pending.

## Report feedback

By default, use `## PR #<number>` for each PR. Group concerns by priority under `###` headings: 🔴 Blockers, 🟡 Needs a decision, 🟢 Non-blocking. Omit empty groups. Rank by impact and urgency. Link threads and group duplicates without losing comments.

For each concern:

- **Type:** Use one emoji and label regardless of priority: 🐛 Correctness, 🛡️ Safety (including security and privacy), ⚡ Performance, 🧩 Design, 🎯 Scope, 🧪 Tests, 📝 Docs, ✨ Polish or ❓ Question.
- **Action:** Fix, answer, decline, defer or seek a decision. Distinguish declined suggestions from invalid claims. Mark duplicates, prior fixes, verified local fixes and agreed deferrals clearly.
- **Why:** Briefly cite the behavior, evidence or trade-off. State what’s unverified.

Use `writing-for-humans` for short, paste-ready replies in the user’s voice. Under `## Draft replies`, link each suggestion to its comment. Skip comments that need no response. Ask about unresolved decisions instead of guessing.

For read-only work, triage, drafts or local fixes only, stop here.

## Apply approved actions

For missing approvals, show one `## Plan` with the patch, checks, commits, branch updates and pushes. Highlight any history rewrite. List proposed resolutions and reply destinations with exact wording unless delegated. Ask **“Approve this plan?”** once.

Recheck remote revisions and threads. Commit approved fixes and use `update-branch` for approved branch updates.

## Close approved threads

A thread is settled only when every concern has a visible fix, a verified answer or an agreed decision. Rejecting a proposed fix doesn’t settle a valid issue.

1. Check the latest replies and confirm any required fix is visible on the affected PRs. Skip resolved or out-of-scope threads.
2. A direct fix in this pass needs no reply if it covers the whole thread. Otherwise explain the outcome inline, including declines, prior fixes and duplicates. Cite evidence or an agreed follow-up. Confirm delivery.
3. Recheck status, scope and replies. Resolve only if still authorized and settled. Confirm resolution.

Check what succeeded before retrying. Renew approval for changes to scope, history rewrites, destinations or non-delegated wording. Report confirmed actions and open items.
