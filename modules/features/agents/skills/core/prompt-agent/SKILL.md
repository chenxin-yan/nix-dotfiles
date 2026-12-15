---
name: prompt-agent
description: Use when drafting a prompt or briefing another agent on a new, bounded assignment.
---

# Prompt an agent

Write directly to the agent. Give it one task it can understand without this chat. Drafting the prompt doesn’t start the agent.

Match the length and format to the task. Cover what applies:

- **Goal:** State the outcome, why it matters and what counts as done. If the reason is unknown, don’t invent it.
- **Context:** Point to the exact file, symbol, commit or URL instead of restating the source. Include only the details the agent needs but can’t look up. Separate facts from possible explanations. Flag what might change and needs rechecking.
- **Scope:** Say what may change, what must stay untouched and where to stop. Preserve the original limits.
- **Result:** Specify how to verify the work and what to return, including uncertainty or blockers.

For parallel work, say what each agent is responsible for. Repeat shared limits in each prompt, not the other agents’ tasks.

Remove secrets, invented details and references the recipient cannot access.
