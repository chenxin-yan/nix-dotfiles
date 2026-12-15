---
name: prune
description: Use when the user wants a cleanup plan or wants to remove unnecessary complexity, redundant tests or stale comments without changing behavior.
---

# Prune

Preserve behavior and public contracts. If the user already approved a specific plan, apply it. Otherwise inspect first and wait for approval before editing.

## What to prune

Within the requested scope, check all three areas unless the user names a subset. What would break or become harder to understand if you removed something?

- **Complexity:** Look for dead code, needless layers, unused options and repeated decisions. Check public exports, configuration, dynamic references and external consumers. Keep independent rules separate even when they look alike. Don’t shift complexity to callers or lose error handling and safeguards.
- **Tests:** What regression would each test catch? Keep distinct failure cases and environments. Remove genuine duplicates and checks that protect nothing. If a test mirrors the implementation or checks internals, preserve useful coverage by asserting an independently known outcome through the caller’s interface.
- **Comments:** Remove restatements. Correct or remove stale explanations. Keep non-obvious constraints, trade-offs and reasons for workarounds that still apply.

Before proposing removal of a patch or workaround, use `verify` when available to test the version in use without it. Remove it and its `TODO:` together once approved.

## Propose one plan

Show what to change, where, why and how you’ll check it. By default, use these exact `##` headings in order and skip empty groups:

- **Cleanup:** Local changes you can justify and check directly.
- **Optional refactors:** Changes that move responsibilities or affect multiple callers. Explain the benefit, cost and risk. Leave them out unless explicitly approved.
- **Keep:** Preserve anything uncertain. Say what evidence is missing.

End the plan with **one approval question** naming exactly what you’ll do now. For example: “Remove the unused helper and redundant comment, leaving the refactor for later?” Omit the question only if there’s nothing to change or the user explicitly wants a proposal only.

## Apply the approved cleanup

Recheck assumptions on resume. Pause any item whose scope or justification has changed.

Before editing, use `verify` when available to establish a baseline. Work in small batches. Update affected references and check for helpers left unused. Flag removals outside the plan instead of making them. Keep regression coverage through the refactor and prune tests last. Rerun affected checks and compare behavior against the baseline. Include the results in one summary of what changed, what you kept and what remains unverified.
