---
name: prune
description: Use when the user wants a cleanup plan or wants to remove unnecessary complexity, redundant tests or stale comments without changing behavior.
---

# Prune

Preserve behavior and public contracts. For review only, return findings without asking to edit. For cleanup, apply an approved plan or propose one first.

## What to prune

Review the entire requested scope unless the user asks for a sample. Track what you examined and report any gaps. Don’t stop at a quota of findings or claim complete coverage from a sample.

Check all three areas unless the user names a subset. What would break or become harder to understand if you removed something?

- **Complexity:** Look for dead code, needless layers, unused options and repeated decisions. Check public exports, configuration, dynamic references and external consumers. Keep independent rules separate even when they look alike. Don’t shift complexity to callers or lose error handling and safeguards.
- **Tests:** For each test and assertion, ask what plausible regression would go undetected without it. Remove one-off probes, tautologies and checks that only verify the setup or mirror the implementation. If that would leave a meaningful behavior untested, replace the check with an independently derived expectation through the caller’s interface. Consolidate overlapping cases without losing distinct failure modes, boundaries, environments or public contracts. Remove helpers and fixtures left unused.
- **Comments:** Remove restatements. Correct or remove stale explanations. Keep non-obvious constraints, trade-offs and reasons for workarounds that still apply.

Before proposing removal of a patch or workaround, confirm the current version works without it. Use `verify` for missing proof. Once approved, remove it with its `TODO:`.

## Propose one plan

Show what to change, where, why and how you’ll check it. By default, use these exact `##` headings in order and skip empty groups:

- **Cleanup:** Local changes you can justify and check directly.
- **Optional refactors:** Changes that move responsibilities or affect multiple callers. Explain the benefit, cost and risk. Leave them out unless explicitly approved.
- **Keep:** Preserve anything uncertain. Say what evidence is missing.

When proposing changes for approval, end with **one question** naming exactly what you’ll do now. For example: “Remove the unused helper and redundant comment, leaving the refactor for later?” Skip it for findings or proposals only.

## Apply the approved cleanup

Recheck assumptions on resume. Pause any item whose scope or justification has changed.

Before editing, use `verify` when available to establish a baseline. Work in small batches. Update affected references and check for helpers left unused. Flag removals outside the plan instead of making them. Keep regression coverage through the refactor and prune tests last. Rerun affected checks and compare behavior against the baseline. Include the results in one summary of what changed, what you kept and what remains unverified.
