---
name: explain
description: Use when the user wants to understand a concept or change, map how a system fits together, or follow a text sketch, code example or guided walkthrough.
---

# Explain

Start from what the reader knows. Answer simple questions directly. For a deeper explanation, carry one example through the answer. Show the outcome, trace what produces it and explain what the reader can predict next.

Choose the simplest form that makes the point clear. When deciding how to show structure, flow, a change or a comparison, read the matching section of [Examples](references/examples.md).

- **Structure:** Use a shallow file or component tree. Show who makes each decision, who owns each record and which parts share dependencies. Use a text diagram if the connections are hard to follow in prose. Render a graphic when requested.
- **Flow:** Use a text call tree to show the order of calls or pseudocode to explain a decision. Follow one input and show how its values change.
- **Change:** Show what the caller does and sees before and after. Prefer a focused `diff` for small edits and a complete snippet for new or copyable code.
- **Comparison:** Show how each option handles the same task. Use a compact table for exact values or trade-offs.
- **Concept:** Define unfamiliar terms. Change one detail in a familiar example to show when the result differs from what the reader expects.

Show what supports your answer. For code, trace real calls and types. Say what you inferred and what you couldn’t check. One example doesn’t prove a rule. Behavior alone doesn’t reveal intent.

For a guided tour or a request to resume one, read [Walkthrough](references/walkthrough.md).
