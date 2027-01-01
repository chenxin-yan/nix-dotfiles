---
name: code-review
description: Use when the user wants a general code review, a readiness verdict or an assessment of design, simplicity, idioms or feature creep. Skip focused correctness checks and PR or stack reviews.
---

# Code review

Give one read-only assessment. Don’t edit, publish or merge.

## Coordinate the review

If assigned as a reviewer, return findings, evidence and gaps without delegating further.

A code review request authorizes and requires independent reviewers. Use the `swarm` skill to run parallel, read-only reviews of the same target and requirements. Divide questions by risk. Together, reviewers must cover all three areas within the requested scope. Ask each reviewer to follow the instructions for their assigned areas:

- Use the `review` skill to check correctness, safety and regressions.
- Use the `audit` skill to find structural risks, recurring failures and unjustified workarounds.
- Use the `prune` skill to flag unnecessary complexity, tests or comments. Findings only; don’t ask to apply changes.

If a required reviewer or review area is missing, report the blocker instead of giving a verdict.

A review doesn’t require a diff. For changes, check the base, head and local edits. Flag omissions and unrelated additions, not necessary safeguards. Check project standards and idioms for the installed version. A preference alone isn’t a defect.

## Check the evidence

The coordinator owns shared checks. Use the `verify` skill to assess evidence from this task. Reuse results when the revision and conditions match. For requested fresh checks or gaps that could change the verdict, assign each check once. Share observations, not conclusions.

Try to disprove findings. For design findings, show a concrete consequence or simpler alternative. Resolve disagreements by evidence, not votes. Distinguish confirmed defects from risks and unverified claims. On re-review, recheck affected findings and mark what’s resolved.

## Write one review

Group findings by cause, highest impact first. Use short descriptive titles and emoji where helpful. Give the location, impact and smallest sound fix. By default, use these `##` headings in order and omit empty finding sections:

- **Recommendation:** Give the verdict and why, including what prevents acceptance.
- **Blockers:** What must change before acceptance.
- **Improvements:** Worthwhile in-scope changes that aren’t blockers.
- **Follow-ups:** Separate work, including unrelated debt and larger optional refactors.
- **Coverage:** What reviewers checked and where evidence is missing. Note approved exceptions with their location, reason and removal condition.
