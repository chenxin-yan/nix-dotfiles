---
name: one-prompt
description: Take an agreed change to a PR or stack ready for human review.
disable-model-invocation: true
---

# One prompt away

An explicit request to deliver with `one-prompt` approves in-scope commits and non-force pushes, including verified CI and bot fixes. It delegates writing and opening the PRs at the agreed destination. Carry this approval through the workflow without asking again.

Respect narrower limits. Clarify ambiguous targets. Get separate approval for scope changes, published history rewrites, media uploads, posting replies or resolving threads.

## Deliver the change

Resume at the first unfinished step. Reuse current evidence and recheck what changed.

1. **Implement.** Use `implement` for unfinished work and `verify` for gaps in behavioral evidence, including likely regressions. Capture proof of visible behavior and interactions while the test environment is available.
2. **Review.** Use `code-review` for independent review before publishing. Use `implement` for confirmed in-scope fixes and recheck affected behavior and new risks. Leave optional refactors for separate approval.
3. **Publish.** Give `pr` the reviewed changes, evidence, destination and approvals. Have it prepare and publish one PR or a linear stack and confirm each result.
4. **Follow through.** Use `babysit-pr` until each PR is ready for human review or blocked. If bot threads block readiness, request any missing approvals for replies and resolutions together.

## Report

By default, use these `##` headings in order and omit empty sections:

- **Outcome:** Ready for human review or not, and why. Don’t claim readiness with missing evidence.
- **Changes:** What changed in this pass.
- **Verification:** Identify the revision independently reviewed, any later changes and what was verified or remains unverified on the final revision.
- **PR status:** Links, revisions, CI, feedback, suggested replies and monitoring status.
- **Open items:** Decisions, blockers and where to resume.
