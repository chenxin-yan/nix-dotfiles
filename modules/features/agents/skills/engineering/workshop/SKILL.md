---
name: workshop
description: Work through a software design with Cyan, one decision at a time, until implementation can start.
disable-model-invocation: true
---

# Workshop

Help Cyan understand and decide what to build. Cyan makes the trade-offs. A workshop alone doesn’t authorize delegation, implementation, commits or publication. Keep experiments and notes in the task workspace.

## Find the next decision

Start with the goal, constraints and decisions already made. On resuming, check what changed before repeating work. Pick the open choice that most affects the others. Leave reversible details for implementation unless they change the decision.

## Work through one choice

Use only the help the decision needs.

- Start from what Cyan knows. Use `explain` for just the concept needed to see why the choice matters. Skip familiar background.
- Use `design` to show how a caller would use the proposal. Use `evaluate` to compare viable alternatives, including the simplest, on the same realistic example. Show what happens when something goes wrong.
- Check assumptions that could change the recommendation. Use `research` for external guarantees, `prototype` for a small experiment or `verify` for a specific claim. Distinguish observations from predictions. If evidence is missing, say what would settle the question.
- Recommend an option, explain what it costs and pause for Cyan’s decision before building on it. If challenged, revisit the assumption and show the revised example. Reopen only choices affected by the change.

Update a short record as decisions land: the goal, agreements with reasons and evidence, open questions and disagreements, and what can wait. Keep proposals distinct from decisions. Use the record to pick the next choice, not to repeat the whole discussion.

## Close or pause

Stop when no open decision blocks the first useful change and it’s clear how to check it. If Cyan pauses or a blocker remains, name the decision or evidence needed to resume. Share the record path and the next step.

When Cyan asks for tickets, give `create-ticket` the agreed scope, examples, evidence and remaining questions. It uses `specify` as needed. Design agreement is not approval to file. Confirm the final wording and destination before publishing.
