---
name: writing-for-agents
description: Use when creating, editing or reviewing agent skills, AGENTS.md, CLAUDE.md or standing system prompts.
---

# Writing for agents

Assume a capable agent without this conversation or workspace. Name the subject and goal. Supply context the agent can’t find or infer. Keep one-off choices in the task prompt.

## Read the relevant guide

- [Skills](references/skills/authoring.md) for reusable capabilities.
- [Repository instructions](references/instructions/repository.md) for project rules in `AGENTS.md`, `CLAUDE.md` or similar files.
- [System prompts](references/instructions/system-prompts.md) for a standing role and its authority.

## Write the rule

- Use plain language. Say who does what. Explain unfamiliar technical terms.
- Start with limits, approvals and when to stop. Give the inputs, actions and how to check the result.
- Update the existing rule for a decision. Add a rule only for a new decision. Link to live configuration rather than copying it. Say when to read each reference.
- Explain trade-offs that aren’t obvious. Use examples when the rule could be misunderstood.
- When rules conflict, follow the higher-priority rule. If in doubt, explain the conflict and ask before changing either.

Make substantial drafts shorter before returning them. Cut repetition and obvious explanations, not constraints, exceptions or checks. Don’t invent defaults to fill gaps.

Return the draft or changed paths, key decisions, checks and remaining gaps.
