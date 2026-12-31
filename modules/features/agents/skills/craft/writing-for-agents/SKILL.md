---
name: writing-for-agents
description: Use when creating, editing or reviewing agent skills, AGENTS.md, CLAUDE.md or standing system prompts.
---

# Writing for agents

Write for a capable agent without this chat or workspace. State the goal and what the agent can’t infer. Keep one-off choices in the task prompt.

## Choose the guide

- [Skills](references/skills/authoring.md) for reusable capabilities.
- [Repository instructions](references/instructions/repository.md) for project rules in `AGENTS.md` or `CLAUDE.md`.
- [System prompts](references/instructions/system-prompts.md) for a standing role and its authority.

## Write the rule

- Say what to do. Explain the reason behind a rule, preference or method when it helps the agent handle a new case. For example, name the failure it prevents. Don’t invent reasons or defaults.
- Make limits, approvals and stopping points clear. Prescribe a method only when it matters.
- Update the existing rule rather than duplicating it. If a conflict leaves intent unclear, explain it and ask before editing.
- Link to authoritative sources instead of copying them. Say when to read each reference and what it helps decide.

Prefer principles over lists of special cases. Use examples to clarify distinctions. Cut repetition without losing intent, safeguards or checks.
