---
name: workshop
description: Plan and design software or systems, one decision at a time, until implementation can start.
disable-model-invocation: true
---

# Workshop

Decide what to build with the user. Keep the decision record and experiments in the task workspace. A workshop alone doesn’t authorize delegation, implementation, commits or publication.

## Agree on scope

Reuse settled decisions. On resume, check what changed. Record the smallest useful outcome, how to check it and what’s out of scope. If the boundary is unclear, propose one and confirm it before exploring solutions.

Defer additions the outcome can safely do without. Flag blockers. Before expanding scope, explain the cost and what would slip, then get the user’s agreement.

## Work through one choice

Start with the choice that most affects the rest. Leave reversible details for implementation. Use only the help this decision needs:

- For unfamiliar concepts, load the `explain` skill.
- For caller behavior and failure cases, load the `design` skill.
- When weighing alternatives, load the `evaluate` skill to compare options against the simplest one.
- When external guarantees matter, load the `research` skill to check them.
- For an experiment, load the `prototype` skill.
- When a specific claim needs proof, load the `verify` skill to test it.

Keep the example consistent when explaining, designing and comparing options.

Check assumptions that could change the recommendation. If evidence is missing, say what would settle the question.

Recommend an option, explain its cost and wait for the user’s decision before building on it. If challenged, revisit the assumption and show the revised example. Reopen only affected choices.

Record each agreement with its reasons and evidence. Keep proposals, open questions and deferrals separate.

## Offer a ticket

When a settled decision is worth tracking, ask once: “Want me to draft a ticket for this?” Group related choices into one offer and respect the answer.

For requested drafts, load the `create-ticket` skill to write them from the agreed change, rationale, scope, exclusions, examples, evidence and open questions. It decides how to group the work. Design agreement isn’t approval to file.

## Close or pause

Stop when the agreed scope is ready to implement and test. Share the record path and next step. If paused or blocked, say what’s needed to resume.
