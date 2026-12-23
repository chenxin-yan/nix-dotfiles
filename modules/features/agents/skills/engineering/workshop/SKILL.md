---
name: workshop
description: Plan and design software or systems, one decision at a time, until implementation can start.
disable-model-invocation: true
---

# Workshop

Decide what to build with the user. Keep the decision record and experiments in the task workspace. A workshop alone doesn’t authorize delegation, implementation, commits or publication.

## Agree on scope

Record the smallest useful outcome, how to check it and what’s out of scope. Reuse settled decisions. On resume, check what changed. Confirm unclear boundaries before exploring solutions.

Defer additions the outcome can safely do without. Flag blockers. Before expanding scope, explain the cost and what would slip, then get the user’s agreement.

## Work through one choice

Start with the choice that most affects the rest. Leave reversible details for implementation. Use only the help this decision needs:

- `explain` for unfamiliar concepts, `design` for caller behavior, `evaluate` for trade-offs. Use the same example.
- `research` for external guarantees, `prototype` for an experiment or `verify` for a specific claim.

Recommend an option, explain its cost and wait for the user’s decision. Say what evidence would settle any uncertainty. If an assumption or decision changes, revisit only what it affects.

Record each agreement with its reasons and evidence. Keep proposals, open questions and deferrals separate.

## Offer a ticket

When a settled decision is worth tracking, ask once: “Want me to draft a ticket for this?” Group related choices into one offer and respect the answer.

For requested drafts, give `create-ticket` the relevant record and examples. Design agreement isn’t approval to file.

## Close or pause

Stop when the agreed scope is ready to implement and test. Share the record path and next step. If paused or blocked, say what’s needed to resume.
