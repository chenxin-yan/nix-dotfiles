---
name: code-review
description: Use when the user wants code reviewed for correctness, regressions, simplicity, design quality, idiomatic practices, feature creep or readiness to ship.
---

# Code review

Is the implementation correct and safe? Could it be simpler without losing any guarantees? A review alone doesn’t authorize edits, publication or merging.

## Challenge the implementation

Identify what to review and what it should do. For a change, confirm the base, revisions and relevant local edits. For a snippet or snapshot, work from the supplied evidence and state its limits.

Trace relevant callers, dependencies, contracts and tests, even outside the diff. Keep findings within the requested scope. Include failures a change causes or exposes in unchanged code.

Choose [review angles](references/review-angles.md) by risk and user priorities. Check applicable project standards, simplicity and framework idioms even when tests pass.

- **Assigned reviewer:** Inspect the code yourself. Return findings without editing or delegating.
- **Review lead:** Run independent reviews in parallel by default, using `swarm` when available. Give each reviewer a fresh context, the same target and requirements, and a distinct question. Share only material their provider may access. Collect findings before sharing conclusions.

Try to disprove each finding. Reproduce serious failures when safe and feasible. Resolve disagreements with evidence, not votes. Recheck findings if the target changes.

## Write one review

Combine findings into one review. By default, use these `##` headings in order. Omit empty finding sections:

- **Recommendation:** Say what you recommend and why, even with no findings. If risks remain or required checks or reviews are missing, say what you need before recommending acceptance.
- **Blockers:** What must change before acceptance.
- **Improvements:** Worthwhile but optional changes.
- **Follow-ups:** Separate work. Briefly explain important deferrals or rejected suggestions.
- **Coverage:** Say what you checked, what remains unverified and whether the review was solo or incomplete. Include this even when no issues were found.

Group findings by cause, highest impact first. Use short, descriptive titles and emoji where they help. For each finding, give the location, demonstrate the impact and suggest the smallest sound fix. Distinguish defects from design costs. On re-review, mark resolved and open concerns.
