---
name: tdd
description: Use when building or fixing behavior test-first, starting with a failing test and working through a red-green-refactor cycle.
---

# Test-driven development

Build one observable behavior at a time. Derive expected results from the requirement or a worked example, not the implementation. At a limit, cover the exact value and both sides.

On resume, use the code and test results to find where to continue. Before implementing, make sure the test can run and the expected result is clear.

1. **Red.** Choose the next behavior. Add or reuse a test through the caller’s interface. Run it and confirm the failure demonstrates the missing behavior. A broken setup doesn’t count.
2. **Green.** Make the smallest change that satisfies the test. Check the affected suite for regressions.
3. **Refactor.** If you simplify the code, rerun the affected tests before moving on.

Report the initial failure and final test results.
