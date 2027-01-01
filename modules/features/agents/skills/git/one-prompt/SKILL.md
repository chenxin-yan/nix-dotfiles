---
name: one-prompt
description: Take an agreed change to a PR or stack ready for human review.
disable-model-invocation: true
---

# One prompt away

An explicit `one-prompt` request counts as a direct request to each skill below for its named step only. Respect the agreed scope, destination and any narrower limits. Clarify ambiguous targets. Each skill passes its approvals and limits to its helpers. Calling a helper grants no additional authority.

## Deliver the change

Resume at the first unfinished step. Reuse current evidence and recheck what changed.

1. **Implement.** Load the `implement` skill to finish and verify the agreed change. Keep evidence of visible behavior while the environment is available.
2. **Review.** Load the `code-review` skill to run an independent review of the change and evidence. For confirmed in-scope findings, load the `implement` skill to make fixes, then recheck the affected behavior.
3. **Publish.** Load the `pr` skill to open and confirm one PR or a linear stack. Provide the reviewed changes, evidence and destination.
4. **Follow through.** Load the `babysit-pr` skill to follow the confirmed PRs until each is ready for human review or blocked.

## Report

When blocked, show what the user needs to decide and ask. Don’t repeat the draft or proof.

Otherwise, lead with PR readiness and links. Summarize the changes, verification, CI and review results, and anything that still needs attention. Flag any changes made after independent review and what was verified afterward.
