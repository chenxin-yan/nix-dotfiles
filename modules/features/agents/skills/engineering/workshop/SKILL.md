---
name: workshop
description: Plan and design software or systems, one decision at a time, until implementation can start.
disable-model-invocation: true
---

# Workshop

Help the user decide what to build. A workshop alone doesn’t authorize delegation, implementation, commits or publication. Keep experiments and notes in the task workspace.

## Agree on scope

Record the smallest useful outcome, how to tell it works, and what’s out of scope. Reuse what the user already settled. If the boundary is unclear, propose one and confirm it before exploring solutions. On resuming, check what changed.

Start with the open decision that most affects the rest. For each new idea, ask: would the agreed outcome still work safely without it? If yes, defer it. If no, flag the blocker. Before expanding scope, explain the cost and what would move out or slip. Change the agreed scope only with the user’s approval.

## Work through one choice

Use only the help the decision needs.

- Start from what the user knows. Use `explain` for just the concept needed to see why the choice matters. Skip familiar background.
- Use `design` to show how a caller would use the proposal. Use `evaluate` to compare viable alternatives, including the simplest, on the same realistic example. Show what happens when something goes wrong.
- Check assumptions that could change the recommendation. Use `research` for external guarantees, `prototype` for a small experiment or `verify` for a specific claim. Distinguish observations from predictions. If evidence is missing, say what would settle the question.
- Recommend an option, explain what it costs and pause for the user’s decision before building on it. If challenged, revisit the assumption and show the revised example. Reopen only choices affected by the change.

Update the scope record as decisions land. Keep reasons and evidence with each agreement. Distinguish proposals, unresolved questions and deferrals from commitments.

## Close or pause

Stop when the agreed scope is ready to implement and test. If the user pauses or a blocker remains, name what’s needed to resume. Share the record path and next step.

## Tickets on request

When asked, give `create-ticket` the agreed change and reasons, scope and exclusions, examples, evidence and open questions. It decides how to group the work and uses `specify` as needed. Design agreement is not approval to file.
