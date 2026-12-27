---
name: verify
description: Use when the user wants proof that a specific behavior, fix or requirement holds on the target they care about.
---

# Verify

If asked only to assess supplied evidence, say what it shows without claiming a fresh run. Otherwise test each claim in scope yourself, even if the same revision passed earlier.

## Test the behavior

- Confirm the target, revision, conditions and expected result. If the claim or target is unclear, ask for what’s missing.
- Use the real interface in the closest safe environment: a browser against the dev server or build for web flows, the shipped artifact for releases.
- Check the full outcome, not just a success message. Say what source inspection, mocks or other substitutes can’t prove.
- Choose realistic conditions that would expose a failure. Check intermediate states when the final result could hide it. When safe and possible, compare the same case under matching conditions before and after. For fixes, show the failure first.
- Check relevant boundaries, failures and affected callers. Within the user’s limits, investigate conflicts until you can give a verdict or explain what blocks it.

## Show the proof

Show what the user or caller did and what actually happened. Choose the smallest proof that someone unfamiliar with the implementation can judge.

1. **Direct proof.** For appearance, a screenshot suffices. For interactions or motion, record the actual action and result in a short video. If recording is unavailable, use ordered screenshots. For nonvisual behavior, show actual inputs and outputs, saved state or measurements. Compare before and after side by side when helpful.
2. **Supporting evidence.** Use a trace, log or test excerpt only to explain the result or its limits. Don’t make a video of code, logs, test output or commentary in place of the behavior itself. If a requested video adds nothing, explain why and show the direct evidence instead.
3. **Reproduction details.** Keep exact commands, outputs, exit statuses and logs available. Share them only when they explain the result or the user asks.

Inspect and redact evidence before sharing. Embed visuals beside the result when supported. Otherwise link to an accessible file.

## Report

Lead with the answer and put the proof beside it. For a simple result, stop there. When helping with another task, fold the result into its report.

For mixed results, distinguish **failed**, **passed** and **unverified** without repeating the evidence. A broken target is a failure; missing access is a gap. Say what would settle each gap. Skip setup details and passing checks that don’t affect the conclusion.
