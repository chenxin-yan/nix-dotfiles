# Common workflows in Cyan’s skill library

Start with the result you still need; skip earlier steps when you already have them. **→** means one result can inform the next, not that both must run. For single-skill outcomes, see [Mental models](mental-models.md).

## “Build or design a feature”

- **Unclear requirements:** `grill` → `specify`.
- **Uncertain approach:** `ideate` / `research` → `evaluate` (add `second-opinion` if independent model judgment could change a high-stakes call).
- **Decide iteratively together:** request `workshop` **by name** → optional `create-ticket` (design agreement isn’t approval to file). For a proposal alone, use `design`.
- **Unproven assumption:** `prototype` before committing to a design.
- **Clear scope:** `implement` (or `tdd` for test-first), then `verify` if fresh proof is needed.

## “Pick up or triage work”

- **Mixed backlog:** `triage` to rank by urgency, or `create-ticket` (calls `specify` only for missing requirements).
- **Take over one ticket:** request `pickup` **by name** (recommends without edits, or passes a self-contained brief to `implement` for one local change—no commit or push). Skip `pickup` if you already have a clear brief.

## “Investigate a slowdown or drop workarounds”

- **Slowdown:** `diagnose` → `implement` → `verify` → `benchmark` for claimed speedups.
- **Workarounds:** `audit` (check what still applies) → `upgrade` (if a fix shipped upstream) → `prune` (remove verified-obsolete workaround and its `TODO:` together).

## “Which kind of review do I need?”

Choose the question and scope separately (a function, a PR or a whole codebase):

- **General readiness verdict:** `code-review` (requires independent reviewers via `swarm`; read-only).
- **Focused correctness/safety check:** `review` (direct, no delegation).
- **Review a PR or stack (with staged comments/submission):** `pr-review`.
- **Demonstrate one claim:** `verify`. **Systemic risks:** `audit`. **Cleanup plan:** `prune`. **Prevent recurrence:** `guardrails`.

## “Ship a change”

- **Step by step:** `code-review` → `update-branch` (say “local only” to skip pushing) → `pr` (wording alone stops locally) → `address-feedback` / `babysit-pr` (watch-only is read-only).
- **End to end for an agreed change:** request `one-prompt` **by name** (runs `implement` → `code-review` → `pr` → `babysit-pr`).

## “Pause, resume or improve how agents work”

- **Resume a thread:** `reorient` for current state, or request `catch-up` **by name** for a strictly read-only check of what changed (no tests, services or branch edits).
- **Transfer work:** `handoff` for ongoing work; `prompt-agent` for a new bounded assignment.
- **Inspect agent behavior:** request `reflect` **by name** for one action; `retro` for recurring patterns across sessions.
