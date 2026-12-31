---
name: diagnose
description: Use when the user wants to find the cause of a failure, unexpected behavior or performance regression.
---

# Diagnose

Show what causes the symptom. Diagnosis stops at confirming the cause; don’t apply a fix unless asked, and restore any temporary probe. A recent change or a plausible explanation is a clue, not proof.

1. **Pin down the failure.** State the expected and actual behavior. Reproduce the failure or find a trace. Compare it with a working case. Redact secrets and private data before sharing evidence. For a slowdown, first locate where the time goes.
2. **Test possible causes.** Start with what you know and what you’ve ruled out. What would you see if each explanation were true? Run the smallest safe check that tells them apart. Change one thing at a time.
3. **Confirm the cause.** Find the step that produced the failure. If safe, change the suspected condition and restore it. Does the symptom disappear and return? For intermittent failures, compare failure rates under matched conditions. If you can’t run the check, use independent evidence and explain its limits.

Lead with the cause or say it’s unconfirmed. Rank possible causes only when the evidence supports it. For each, explain what points to it, what’s unknown and what would confirm or rule it out. Recommend a check that distinguishes the possibilities rather than guessing at a fix.

For longer diagnoses, default to **Cause**, **Evidence** and **Next check**. Omit the last section if no check remains.
