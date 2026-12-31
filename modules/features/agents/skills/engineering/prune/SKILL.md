---
name: prune
description: Use when the user wants a code cleanup plan or wants to remove unnecessary complexity, redundant tests or stale comments without changing behavior.
---

# Prune

Preserve behavior and public contracts. For review only, return findings without asking to edit. For cleanup, apply an approved plan or propose one first.

## What to prune

Review the full scope unless asked to sample. Track coverage and report gaps.

Check complexity, tests and comments against `engineering.md` unless the user names a subset. What would break or become harder to understand if you removed something?

- **Complexity:** Look for dead code, needless layers, unused options and repeated decisions. Check public exports, configuration, dynamic references and external consumers before calling code dead.
- **Tests:** Remove one-off probes, tautologies, upstream-only checks and unused helpers or fixtures. Combine tests only if they cover the same failures, boundaries, environments and contracts.
- **Comments:** Remove restatements and fix stale explanations while preserving non-obvious constraints, trade-offs and workaround reasons.

Before proposing removal of a patch or workaround, use `verify` for any missing proof that the current version works without it. Remove its `TODO:` only with the approved change.

## Propose one plan

Show what to change, where, why and how you’ll check it. By default, use these `##` headings in order and omit empty sections:

- **Cleanup:** Local changes you can justify and check directly.
- **Optional refactors:** Changes that move responsibilities or affect multiple callers. Explain the benefit, cost and risk. Leave them out unless explicitly approved.
- **Keep:** Preserve anything uncertain. Say what evidence is missing.

When seeking approval, end with **one question** naming exactly what you’ll do now. For example: “Remove the unused helper and redundant comment, leaving the refactor for later?” Skip the question for review-only or plan-only requests.

## Apply the approved cleanup

Recheck assumptions on resume. Pause any item whose scope or justification has changed.

Use `verify` to establish a baseline. Work in small batches. Update references and flag removals outside the plan instead of making them. Preserve coverage through the refactor and prune tests last.

Rerun affected checks against the baseline. Summarize what changed, what you kept and what remains unverified.
