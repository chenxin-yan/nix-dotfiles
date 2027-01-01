---
name: one-prompt
description: Take an agreed change to a PR or stack ready for human review.
disable-model-invocation: true
---

# One prompt away

An explicit `one-prompt` request counts as a direct request to each skill below for its named step only. Respect the agreed scope, destination and any narrower limits. Clarify ambiguous targets. Each skill passes its approvals and limits to its helpers. Calling a helper grants no additional authority.

## Deliver the change

Resume at the first unfinished step. Reuse current evidence and recheck what changed.

1. **Implement.** Use `implement` to finish and verify the agreed change. Keep evidence of visible behavior while the environment is available.
2. **Review.** Give `code-review` the change and evidence for independent review. Send confirmed in-scope findings back to `implement` for fixes and recheck them.
3. **Publish.** Give `pr` the reviewed changes, evidence and destination to open and confirm one PR or a linear stack.
4. **Follow through.** Use `babysit-pr` on the confirmed PRs until each is ready for human review or blocked.

## Report

When blocked, show what the user needs to decide and ask. Don’t repeat the draft or proof.

Otherwise, lead with PR readiness and links. Summarize the changes, verification, CI and review results, and anything that still needs attention. Flag any changes made after independent review and what was verified afterward.
