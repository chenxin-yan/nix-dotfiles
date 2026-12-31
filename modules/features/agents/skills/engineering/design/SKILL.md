---
name: design
description: Use when the user wants to design or rethink a software interface, API, component boundary or architecture.
---

# Design

Design stops at the proposal; it doesn’t authorize implementation. Start with what people need to do. Show how they would use the design before settling on how to build it.

## Understand the problem

Study related interfaces and existing callers. If there are no callers yet, sketch a realistic example and label it as such. Separate requirements and agreed decisions from habits. Could you reuse what exists or move a decision instead of adding a feature?

Check a convention’s original guidance and why it works for similar callers. Does it fit yours?

For public APIs, libraries, frameworks or extension points, use [Designing interfaces](references/interfaces.md) to check what first-time callers must know.

## Find a simple model

Describe the design in a few rules. Who owns the data, makes each decision and performs each action? Pick a likely change and show which parts would need edits. Keep a boundary if it hides complexity from callers or lets two parts change independently.

## Try it from the caller’s side

- Show typical use, a failure and, where relevant, customization. Compare alternatives on the same example, including the simplest option.
- Try a related case. Can the caller predict how it works without learning another rule?
- If the example needs a workaround or a warning about an easy mistake, revisit the design before adding instructions.

Recommend a design and explain its trade-offs. For changes to an existing design, check compatibility and migration costs. Say what you tested, what’s still a sketch and which decisions remain open. When the user challenges a choice, revisit the assumption behind it and show the revised example.
