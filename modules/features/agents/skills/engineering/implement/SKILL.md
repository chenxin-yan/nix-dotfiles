---
name: implement
description: Use when the user wants to add a feature, fix a bug or finish a local code change.
---

# Implement

Make the smallest complete change. Preserve unrelated edits. Commit or publish only with approval.

1. **Define success.** Check what works today. Clarify what should change and what must keep working. If the cause of a failure is unclear, use `diagnose` to establish it.
2. **Implement.** For test-first work, use `tdd`. Trace the behavior from its callers. Change the code responsible for it, then update affected callers, tests and docs.
3. **Verify the result.** Review the full diff. Reuse evidence from this task when the final code and conditions match. Use `verify` for requested fresh checks and for behavior or likely regressions the evidence doesn’t cover.

Give one summary of what changed, what passed, what failed and what you couldn’t check.

## Before making an exception

- **Upstream defect:** Show which contract fails in the version in use. Check for a supported fix before proposing a patch or workaround, including a wrapper that compensates for the defect.
- **Failing check:** Fix real violations. If the rule conflicts with a requirement, demonstrate the conflict and propose the narrowest exception.

Get approval for the specific exception and its scope before applying it. For temporary fixes, add a `TODO:` with the reason, removal condition and upstream link if available. For generated or comment-free files, put the note in nearby maintained source or docs and name the affected path and setting. Point the user to the note.
