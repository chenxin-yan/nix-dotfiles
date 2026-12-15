---
name: audit
description: Use when the user wants to audit for risks, recurring problems, architectural weaknesses or technical debt, or revisit TODOs, FIXMEs, patches and workarounds.
---

# Audit

Find and prioritize risks within the scope the user sets. An audit alone doesn’t authorize changes.

## Investigate

Check the user’s concerns against requirements and actual use. Start where a failure would matter most.

- For design or architecture concerns, read [Architecture](references/architecture.md).
- For an inventory of technical debt or a review of TODOs, FIXMEs, patches or workarounds, read [Deferred work](references/deferred-work.md).

Trace the behavior, decisions and dependencies relevant to the question. Look for failure cases, gaps in test coverage and counterexamples to your conclusions.

## Report

By default, use these `##` headings in order and omit empty sections:

- **Summary:** State the main risk, or say no problems were found in what you checked.
- **Findings:** Group symptoms by cause, highest impact first. Show the evidence, who is affected and how. Separate confirmed problems from open questions.
- **Recommendations:** Match each actionable finding to the smallest useful improvement.
- **Coverage:** Say what you checked, what you excluded and what you couldn’t verify. A clean sample doesn’t prove the whole system is sound.
