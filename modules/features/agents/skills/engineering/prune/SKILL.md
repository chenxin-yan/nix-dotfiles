---
name: prune
description: Use when the user wants a code cleanup plan or wants to remove unnecessary complexity, redundant tests or stale comments without changing behavior.
---

# Prune

Preserve behavior and public contracts. For review only, return findings without asking to edit. For cleanup, apply an approved plan or propose one first.

## What to prune

Review the full scope unless asked to sample. Track coverage and report gaps.

Check all three areas unless the user names a subset. What would break or become harder to understand if you removed something?

- **Complexity:** Look for dead code, needless layers, unused options and repeated decisions. Check public exports, configuration, dynamic references and external consumers. Keep independent rules separate even when they look alike. Don’t shift complexity to callers or lose error handling and safeguards.
- **Tests:** What regression in our code, configuration or integration would each assertion catch? Flag assertions that only verify upstream behavior.
  - Remove one-off probes, tautologies and checks that only confirm setup or mirror the implementation. If that leaves a gap, test the caller’s result against an independent expectation.
  - Combine tests only if they cover the same failures, boundaries, environments and contracts. Remove unused helpers and fixtures.
- **Comments:** Remove restatements and correct stale explanations. Preserve non-obvious constraints, trade-offs and reasons for workarounds.

Before proposing removal of a patch or workaround, check that the current version works without it. If evidence is missing, use the `verify` skill to get it. Remove its `TODO:` only with the approved change.

## Propose one plan

Show what to change, where, why and how you’ll check it. By default, use these `##` headings in order and omit empty sections:

- **Cleanup:** Local changes you can justify and check directly.
- **Optional refactors:** Changes that move responsibilities or affect multiple callers. Explain the benefit, cost and risk. Leave them out unless explicitly approved.
- **Keep:** Preserve anything uncertain. Say what evidence is missing.

When seeking approval, end with **one question** naming exactly what you’ll do now. For example: “Remove the unused helper and redundant comment, leaving the refactor for later?” Skip the question for review-only or plan-only requests.

## Apply the approved cleanup

Recheck assumptions on resume. Pause any item whose scope or justification has changed.

Use the `verify` skill to establish a baseline. Work in small batches. Update references and flag removals outside the plan instead of making them. Preserve coverage through the refactor and prune tests last.

Rerun affected checks against the baseline. Summarize what changed, what you kept and what remains unverified.
