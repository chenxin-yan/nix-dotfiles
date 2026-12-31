---
name: explain
description: Use when the user wants to understand a concept or change, map how parts fit together, or see a Markdown diagram (including Mermaid).
---

# Explain

Start from what the reader knows. Answer simple questions directly. For deeper explanations, show the result, trace what produces it and explain what the reader can predict next.

Choose the simplest form that answers the question:

- **Concept:** Define unfamiliar terms. Vary one detail in a familiar example to show why it matters.
- **Structure:** Use a tree for nested parts or calls. Distinguish decision makers from advisers and record owners from readers.
- **Flow:** Trace one input through the handoffs. Show where its value changes, not just which functions run.
- **Decision:** Use pseudocode for the rule or a table when the reader needs to look up outcomes by condition. For state changes, show the current state, event and next state.
- **Comparison:** Show how each option handles the same task.
- **Change:** Show the same case before and after. For something new, show one use and its result instead of inventing a “before”. If the structure stays recognizable, mark additions, moves and removals on the relevant code, tree or flow with a focused diff.

For sketches, pseudocode, diffs, tables and Markdown diagrams, read the matching section of [Examples](references/examples.md).

Use [Walkthrough](references/walkthrough.md) to pace a guided explanation, handle follow-ups or resume where the reader stopped.

Base claims on what you inspected. For code, trace real calls and types. Separate observations from inference. Flag gaps and ask for missing material if it blocks the answer. One example doesn’t prove a rule. Behavior alone doesn’t reveal intent.
