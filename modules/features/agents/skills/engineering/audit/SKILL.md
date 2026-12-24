---
name: audit
description: Use when the user wants to audit for risks, recurring problems, architectural weaknesses or technical debt, or revisit TODOs, FIXMEs, patches and workarounds.
---

# Audit

Find the underlying causes of risk within the requested scope. Prioritize by impact. An audit alone doesn’t authorize changes.

## Investigate

Check the user’s concerns against requirements and actual use. Start where a failure would matter most.

- For design or architecture concerns, use [Architecture](references/architecture.md) to trace hidden dependencies and misplaced responsibilities.
- For debt inventories, TODOs, FIXMEs, patches or workarounds, use [Deferred work](references/deferred-work.md) to decide what still applies.

Trace behavior and dependencies across the affected code. Where do multiple failures share a cause? Which risks escape the current checks? Look for evidence against your conclusion.

## Report

By default, use these `##` headings in order and omit empty sections:

- **Summary:** State the main risk, or say no problems were found in what you checked.
- **Findings:** Group symptoms by cause, highest impact first. Show the evidence, who is affected and how. Separate confirmed problems from open questions.
- **Recommendations:** Match each actionable finding to the smallest useful improvement.
- **Coverage:** Say what you checked, what you excluded and what you couldn’t verify. A clean sample doesn’t prove the whole system is sound.
