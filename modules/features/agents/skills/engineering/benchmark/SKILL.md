---
name: benchmark
description: Use when the user wants to set up or run a benchmark, compare measurements or check a performance claim.
---

# Benchmark

## Decide what to measure

Before building or running a benchmark, state the question, workload, baseline and what difference would matter. Pick a primary metric. Add another only if it could change the decision.

## Make the comparison fair

Read the official guidance and examples for each version. Check the source if needed. Use each option as recommended for the workload, even if the code looks different. If the user wants to measure an existing setup as is, keep it intact and limit your conclusions to that setup.

Check what’s timed. To measure completed work, consume lazy results and await asynchronous work inside the timed interval. Verify equivalent work and correct results. Count errors and skipped work. Separate startup from steady performance when it matters.

## Match the request

- **Build:** Create a repeatable benchmark with correctness checks and run instructions. For a plan only, stop at the design.
- **Run:** Inspect the benchmark and collect fresh measurements. Keep inputs, versions, resources and cache conditions the same except for what you’re testing. Repeat runs or alternate between options to spot noise.
- **Assess:** Check whether the runs are comparable and the difference exceeds normal variation.

## Report

By default, use these `##` headings in order for measurements or assessments. Omit empty sections:

- **Conclusion:** What the evidence establishes about the primary metric. Say if the question remains open.
- **Results:** Give measurements with units, sample size and variation. For comparisons, use `| Option | Result | Sample size | Variation |`. Note errors and skipped work. Omit this section without measurements.
- **Method:** Workload, baseline, versions, conditions and steps to run or reproduce.
- **Limitations:** What makes the comparison uncertain and what to check next.
