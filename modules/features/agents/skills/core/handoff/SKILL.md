---
name: handoff
description: Use when the user wants a fresh session or another person or agent to take over work already in progress.
---

# Handoff

## Handoff file

Save the handoff as Markdown in the task workspace. Create the workspace if needed. Use the requested filename or `handoff.md`. If it exists, choose an unused name.

Start with the current date, time and time zone. Focus on the work the recipient will take over. Keep only details that change what they should do, check or avoid.

- **State and limits:** Give the goal, settled decisions, constraints and exact approvals. Check earlier reports against current evidence. Resolve or flag conflicts. Separate verified progress from plans and unverified claims. Explain rejected options only to prevent a likely retry.
- **Sources and workspace:** Give paths or URLs and revisions instead of repeating material the recipient can access. If the recipient lacks access, summarize only what you can share. Redact secrets and sensitive personal details. Flag relevant edits, blocked checks, active jobs and anything that may change or expire.
- **Next action:** Identify what may have changed and what to recheck before acting. Give the next step and who must decide, if known. If nothing remains, say so.

Use a short paragraph or, for longer notes, the headings above. Omit empty sections, session history and generic advice.

Read the file back to verify its contents. If you can’t save or verify it, stop and report the blocker.

## Chat reply

Return only:

1. The file’s absolute path.
2. A short prompt the user can paste into a fresh agent session. Tell the agent to read the file at that same absolute path. Name what to recheck, the next step and its limits. If nothing remains, say so instead of assigning new work.
