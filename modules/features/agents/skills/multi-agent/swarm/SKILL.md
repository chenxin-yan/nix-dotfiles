---
name: swarm
description: Use when the user wants multiple agents to split work or explore alternative solutions to the same problem.
---

# Swarm

Coordinate directly. For background work, give one coordinator the assignments, models and limits, and tell the caller how to track it. The coordinator launches workers, not another coordinator.

## Choose an approach

Define success. Check what’s done and assign only what remains.

- Read [Split the work](references/split-work.md) to combine contributions.
- Read [Explore alternatives](references/explore-alternatives.md) when the user requests independent solutions to compare.

Before launch, confirm all selected models are available and each provider can access only authorized material, including files and inherited context. Ask before dropping or replacing a model.

Brief workers on the task, limits and evidence to return, using `prompt-agent` when available. Independent judgments and alternatives need fresh contexts and neutral briefs. Run independent work in parallel, with one writer per checkout.

## Verify and report

Use the harness to wait for results. On failure, preserve partial work and get approval before switching execution methods.

Resolve disagreements with evidence. Check the outcome yourself or through a separate verifier. For fresh proof of behavior, use `verify` when available. Never replace a required independent review with your own.

Give one answer: what’s verified, what’s still running or unresolved and what’s needed to resume.
