---
name: swarm
description: Use when the user wants multiple agents to split work or explore alternative solutions to the same problem.
---

# Swarm

An explicit request authorizes launching workers; planning a swarm doesn’t. Coordinate directly. For background work, give one coordinator the assignments, models and limits, and tell the caller how to track it. The coordinator launches workers, not another coordinator.

## Choose an approach

Define success. Check what’s done and assign only what remains.

- **Split work:** Assign distinct tasks and define how they fit together. Check prerequisites before handing off. For overlapping edits, use one writer or separate checkouts with one integrator.
- **Compare solutions:** Read [Explore alternatives](references/explore-alternatives.md) for independent attempts at the same task.

Follow the standing delegation preferences for model selection. Before launch, check that each provider can access only authorized material, including files and inherited context.

Use the `prompt-agent` skill to brief workers on the task, limits and evidence to return. Independent judgments and alternatives need fresh contexts and neutral briefs. Run independent work in parallel, with one writer per checkout.

## Verify and report

Use the harness to wait for results. On failure, preserve partial work and get approval before switching execution methods.

Collect independent reviews before sharing conclusions. Keep supported findings and resolve disagreements with evidence. Never replace a required independent review with your own.

Check the outcome yourself or through a separate verifier. Test how contributions work together. Follow up only on gaps. If fresh evidence is needed, use the `verify` skill to check the behavior.

Give one answer: what’s verified, what’s still running or unresolved and what’s needed to resume.
