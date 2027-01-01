---
name: implement
description: Use when the user wants to add a feature, fix a bug or finish a local code change.
---

# Implement

Make the smallest complete change. Preserve unrelated edits. Commit or publish only with approval.

1. **Define success.** Check what works today. Clarify what should change and what must keep working. If the cause of a failure is unclear, use the `diagnose` skill to establish it.
2. **Implement.** For test-first work, use the `tdd` skill to drive the change one behavior at a time. Trace the behavior from its callers. Change the code responsible for it, then update affected callers, tests and docs.
3. **Verify the result.** Review the full diff. Reuse evidence from this task when the final code and conditions match. Use the `verify` skill to run requested checks and cover gaps in evidence about behavior or likely regressions.

Give one summary of what changed, what passed, what failed and what you couldn’t check.

## Before making an exception

Follow the engineering guidance on approvals and temporary exceptions. Show the failing contract in the installed version or the conflict between a check and a requirement. Propose the narrowest exception. A wrapper that compensates for an upstream defect counts as a workaround.

Link the upstream issue in the `TODO:` when available. For generated or comment-free files, put the note in nearby maintained source or docs and name the affected path and setting. Point the user to the note.
