---
name: tdd
description: Use when building or fixing behavior test-first, starting with a failing test and working through a red-green-refactor cycle.
---

# Test-driven development

Build one observable behavior at a time. Get expected results from the requirement or a worked example, not the implementation. At a limit, cover the exact value and both sides.

1. **Red.** Choose the next behavior. Add or reuse a test through the caller’s interface. Run it and confirm the failure demonstrates the missing behavior. A broken setup doesn’t count.
2. **Green.** Make the smallest change that satisfies the test. Check the affected suite for regressions.
3. **Refactor.** Simplify while the tests pass. Run them again before starting the next behavior.

When resuming, use the code and test results to find where to pick up. Before implementing, make sure the test can run and the expected result is clear. Report what you saw at each step.
