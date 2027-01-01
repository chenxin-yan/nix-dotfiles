---
name: one-prompt
description: Take an agreed change to a PR or stack ready for human review.
disable-model-invocation: true
---

# One prompt away

An explicit `one-prompt` request authorizes in-scope commits, non-force pushes, verified CI and bot fixes, and writing and opening PRs at the agreed destination. Don’t ask again.

Respect narrower limits. Clarify ambiguous targets. Get separate approval for scope changes, published history rewrites, media uploads, posting replies or resolving threads.

## Deliver the change

Resume at the first unfinished step. Reuse current evidence and recheck what changed.

1. **Implement.** Use `implement` for unfinished work and `verify` for evidence gaps and likely regressions. Capture visible behavior and interactions while the environment is available.
2. **Review.** Use `code-review` for independent review before publishing. Fix confirmed in-scope findings with `implement` and recheck affected behavior and new risks. Leave optional refactors for separate approval.
3. **Publish.** Give `pr` the reviewed changes, evidence, destination and approvals. Have it prepare, publish and confirm one PR or a linear stack.
4. **Follow through.** Use `babysit-pr` until each PR is ready for human review or blocked. Request missing bot reply and resolution approvals together.

## Report

When blocked, show only what the user needs to decide, then ask. Don’t repeat the draft or proof in a status report.

At handoff, state readiness and link each PR. Summarize the change, independently reviewed revision, later edits and verification on the final head. Include CI, feedback, proposed replies, monitoring status and any gaps or next action. Don’t claim readiness with missing evidence.
