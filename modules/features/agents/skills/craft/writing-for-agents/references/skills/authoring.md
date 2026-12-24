# Writing reusable skills

## Define one job

Start with a real request. Reuse or improve an existing skill unless the request needs a distinct result.

State the inputs and result without assuming a caller or workflow. Separate the task from optional follow-ups. Number steps when order matters. Put incidents in tests.

For recurring reports, the reporting skill defines the default fields, order and omissions. Distinguish clean results from missing evidence. Combine helper results into one report and honor the requested format.

- **Create:** Adapt the [template](../../assets/skill-template.md). Drop unused headings.
- **Edit:** Read the skill first. For comparisons, save a baseline before editing if version control lacks the exact original.
- **Review:** Use the [review checklist](testing.md#review-checklist) without editing or running trials.

For coordinated or repeated tasks, use [Workflows](workflows.md) to define handoffs and stopping conditions. Before writing a trigger or verifying changes, use [Testing](testing.md) to check selection and behavior separately.

## Make the skill discoverable

Match `name` to the folder. Use 1–64 characters in total: lowercase letters, digits and single hyphens between words.

- **Automatic:** Describe the need in the user’s words, not the procedure. Start with “Use when…” and make clear when to choose this skill over a similar one. Aim for one sentence under 240 characters.
- **By name:** If the user should choose the skill explicitly, give it a clear label. Set `disable-model-invocation: true` where supported.

“Use when a test passes locally but fails intermittently in CI” distinguishes a flaky test from a routine run. “Runs tests and compares logs” doesn’t.

Selection alone grants no permission. State which actions an explicit request authorizes and which still need approval. Helpers inherit the caller’s limits.

## Load only what’s needed

Keep common rules in `SKILL.md` and conditional detail in references. Use paths relative to the skill folder. Keep templates and checks with their workflow. If packaging inserts shared text, check each rendered caller.

Bundle scripts only for repeated, deterministic work:

- Invoke with an explicit interpreter from the caller’s directory, e.g. `bash "<skill-dir>/scripts/check.sh"`.
- Use command-line flags instead of interactive prompts. Document arguments and exit codes in `--help`.
- Limit stdout, prefer JSON for structured results and send actionable errors to stderr.
- Make reruns safe and support `--dry-run` for writes and deletions.
