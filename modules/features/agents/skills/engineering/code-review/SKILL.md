---
name: code-review
description: Use when the user wants a general code review, a readiness verdict or an assessment of design, simplicity, idioms or feature creep. Skip focused correctness checks.
---

# Code review

Give one read-only assessment. Don’t edit, publish or merge.

## Coordinate the review

If assigned as a reviewer, return your findings without delegating further.

A code review request authorizes and requires independent reviewers. Use `swarm` for parallel, read-only reviews of the same target and requirements. Assign distinct questions by risk. If reviewers are missing, report the blocker instead of giving a verdict.

## Assess the implementation

For changes, check the base, head and local edits. A review doesn’t require a diff. Flag omissions and unrelated additions, not necessary safeguards.

Use the relevant skills within scope:

- `review` for correctness, safety and regressions.
- `audit` for structural risks, recurring failures and unjustified workarounds.
- `prune` for unnecessary complexity, tests or comments. Findings only; don’t ask to apply changes.

Check project standards and idioms for the installed version. A preference alone isn’t a defect.

## Check the evidence

Try to disprove findings. Reuse this task’s evidence across reviewers when the revision and conditions match. Use `verify` for requested fresh checks or when missing behavioral proof could change the verdict. For design findings, show a concrete consequence or simpler alternative.

Resolve disagreements by evidence, not votes. Distinguish confirmed defects from risks and unverified claims. On re-review, recheck affected findings and mark what’s resolved.

## Write one review

Group findings by cause, highest impact first. Use short descriptive titles and emoji where helpful. Give the location, impact and smallest sound fix. By default, use these `##` headings in order and omit empty finding sections:

- **Recommendation:** Give the verdict and why, including what prevents acceptance.
- **Blockers:** What must change before acceptance.
- **Improvements:** Worthwhile in-scope changes that aren’t blockers.
- **Follow-ups:** Separate work, including unrelated debt and larger optional refactors.
- **Coverage:** What reviewers checked and where evidence is missing. Note approved exceptions with their location, reason and removal condition.
