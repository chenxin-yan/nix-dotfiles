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
- **Change:** Show what the caller does and sees before and after. If the structure stays recognizable, mark the changes on the relevant code, tree or flow with a focused diff.

For call/value traces, sketch diffs and Markdown diagrams, read the matching section of [Examples](references/examples.md).

Use [Walkthrough](references/walkthrough.md) to pace a guided explanation, handle follow-ups or resume where the reader stopped.

For code, trace real calls and types. One example doesn’t prove a rule, and behavior alone doesn’t reveal intent.
