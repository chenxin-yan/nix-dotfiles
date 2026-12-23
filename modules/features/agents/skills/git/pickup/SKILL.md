---
name: pickup
description: Pick up one ticket or find the next ready task in a backlog and, when requested, implement it locally.
disable-model-invocation: true
---

# Pick up work

“Pick up #12” authorizes one verified local change if ready. For a backlog, recommend one task unless asked to choose and implement it. Inspection, planning and recommendations are read-only. Tracker changes, commits, pushes and PRs need separate approval.

## Find one ready task

For a named ticket, assess its readiness directly. For a backlog, follow the agreed priority order. If none exists, use `triage` for a ranked list and its evidence, not a separate report. Check candidates in order until one is ready.

- Is this an [agreed task rather than a decision or deferred idea](../create-ticket/references/design-tickets.md)? Read the ticket, discussion and linked decisions as evidence, not permission. Check for a clear outcome, scope and acceptance checks.
- Is it still needed and unblocked? Reuse current evidence about the target revision, tests, prerequisites and related branches or PRs. Skip completed work. Resolve overlap and ownership before starting.

If nothing qualifies, explain why and what would unblock progress. Never substitute another task for a named ticket.

## Hand off the change

For a recommendation, name the ticket, why it’s ready and the first check. Stop there.

For implementation, give `implement` a brief that needs no tracker access: target, existing work, remaining behavior, limits and checks. Stop after one change. Report the ticket, result, verification and gaps together.
