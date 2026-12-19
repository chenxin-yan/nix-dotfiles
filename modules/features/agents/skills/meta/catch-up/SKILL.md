---
name: catch-up
description: Find out what changed since we left this thread and whether the work still matters.
disable-model-invocation: true
---

# Catch up

Stay read-only. Treat earlier requests as context, not permission to resume work.

1. **Check what changed.** Start from the thread’s goal. Recheck only facts that could change the next step. If branch state matters, use only the live-state check from `update-branch` to compare the local branch, remote and base. Don’t sync them.
2. **Assess the evidence.** If a fix or requirement is in question, use `verify` on existing evidence only. Don’t run tests or start services.
3. **Decide what’s left.** Use `reorient` to compare where we left off with what’s true now. Did the goal change, or just the plan?

Flag gaps in the evidence rather than assuming nothing changed.

Give one short recap: the goal and where it stands, what changed, and one next move. If nothing remains, say so. Stop there.
