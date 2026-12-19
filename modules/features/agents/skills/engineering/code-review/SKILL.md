---
name: code-review
description: Use when the user wants a general code review, a readiness verdict or an assessment of design, simplicity, idioms or feature creep. Skip focused correctness checks.
---

# Code review

Is the implementation correct, safe and as simple as it can be without losing guarantees? Give one assessment. Don’t edit, publish or merge.

## Assess the implementation

Confirm the scope, requirements and target. For a change, check the base, head and local edits. Flag missing work and unrelated additions, not safeguards needed to meet the request. A review doesn’t require a diff.

For a full review, consider all three questions. Match the depth to the risk and respect narrower requests.

- **Is it correct?** Use `review` to find contract violations, safety problems and regressions.
- **Is it well designed?** Use `audit` to identify structural risks, recurring failures and unjustified workarounds within scope.
- **Is it necessary?** Use `prune` for findings only: what code, tests or comments could go without losing guarantees? Don’t ask to apply changes.

Check project standards and idioms for the installed version. A preference alone isn’t a defect.

## Coordinate the review

If you’re an assigned reviewer, return your findings without delegating. Otherwise use `swarm` for independent reviews in parallel by default. Assign distinct questions by risk, not one worker per skill. Give reviewers the same target and requirements, fresh contexts and only authorized material. Collect findings before sharing conclusions.

For a solo review, apply the relevant skills directly. If independent review is required but unavailable, report the blocker instead of substituting a solo verdict.

## Check the evidence

Try to disprove findings. Reuse evidence from this task when the revision and conditions still match. Use `verify` for requested fresh checks or when missing behavioral proof could change the verdict. Share the result rather than repeating the check. For design findings, show a concrete consequence or simpler alternative.

Resolve disagreements by evidence, not votes. Distinguish confirmed defects from risks and unverified claims. On re-review, recheck affected findings and mark what’s resolved.

## Write one review

Group findings by cause, highest impact first. Use short descriptive titles and emoji where helpful. Give the location, impact and smallest sound fix. Default to these `##` headings in order. Omit empty finding sections.

- **Recommendation:** Give the verdict and why, including what prevents acceptance.
- **Blockers:** What must change before acceptance.
- **Improvements:** Worthwhile in-scope changes that aren’t blockers.
- **Follow-ups:** Separate work, including unrelated debt and larger optional refactors.
- **Coverage:** What you checked, solo or missing reviews and gaps in evidence. Note approved exceptions with their location, reason and removal condition.
