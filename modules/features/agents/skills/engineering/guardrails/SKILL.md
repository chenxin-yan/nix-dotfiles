---
name: guardrails
description: "Use when a recurring mistake should be impossible by design or caught early by an automated check."
---

# Guardrails

Identify what must stay true. Find a real mistake that broke that rule, why it slipped through and a similar case that should still work.

## Prevent the mistake or catch it early

Use the simplest approach that distinguishes the two cases:

- Can you remove the cause? If two lists drift apart, derive them from one source instead of checking that they match.
- Can the system reject invalid input or usage? Express the constraint in a type, schema or public interface.
- Can existing tooling catch it? Prefer a built-in rule that checks the actual violation over a proxy that can miss it or reject valid cases.
- If the failure only appears at runtime, test what the caller observes.

If the rule needs human judgment, show a case an automated check would get wrong. Leave that decision to review.

## Prove it works

For a proposal, describe how to test both cases. After implementation, use `verify` when available to show the original mistake fails for the intended reason and the valid case passes. Keep existing protections until the replacement is proven. If existing violations prevent rollout, propose rejecting new ones without hiding the old ones.

Give feedback where the mistake happens. Name the offending input or location and the fix. When adding an automated check, keep it read-only and use the same check locally and in CI where available. Report any gaps.
