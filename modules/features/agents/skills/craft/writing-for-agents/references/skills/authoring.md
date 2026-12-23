# Writing reusable skills

## Define one job

Start with a real request. If another skill already gives the user what they need, show how to use it. Split only for a different request with its own useful result.

State the inputs, result and where to stop. Keep optional follow-ups optional. Don’t assume a prior conversation, caller or workflow.

Match the structure to the job. Use short guidance for simple tasks, numbered steps when order matters and questions to guide an assessment. Drop sections that don’t help.

For recurring reports, define the default fields and order in the skill that produces the report. Say what to omit and how to distinguish a clean result from missing evidence. Combine helper results into one report. Respect the user’s requested format.

State durable user preferences and constraints a capable agent wouldn’t infer. Skip generic advice. Keep safeguards that change a decision or prevent harm. Put incidents in tests, not exception lists.

- **Create:** Adapt the [template](../../assets/skill-template.md). Drop unused headings.
- **Edit:** Read the skill and save a comparison copy first.
- **Review:** Use the [review checklist](testing.md#review-checklist). Don’t edit or run trials.

Read [Workflows](workflows.md) for skills that coordinate or repeat tasks. Read [Testing](testing.md) before writing an automatic trigger or verifying changes.

## Make the skill discoverable

Match `name` to the folder. Use 1–64 characters in total: lowercase letters, digits and single hyphens between words.

- **Automatic:** Describe the need in the user’s words, not the procedure. Start with “Use when…” and make clear when to choose this skill over a similar one. Aim for one sentence under 240 characters.
- **By name:** If the user should choose the skill explicitly, give it a clear label. Set `disable-model-invocation: true` where supported.

“Use when a test passes locally but fails intermittently in CI” distinguishes a flaky test from a routine run. “Runs tests and compares logs” doesn’t.

Selection alone grants no permission. State which actions an explicit request authorizes and which still need approval. Helpers inherit the caller’s limits.

## Load only what’s needed

Keep common rules in one `SKILL.md`. Link to references for specific cases. Say when to read each one and use paths relative to the skill folder. Keep templates and checks with the workflow that uses them. If packaging inserts shared text, check the complete instructions each caller receives.

Bundle scripts only for repeated, deterministic work:

- Invoke with an explicit interpreter from the caller’s directory, e.g. `bash "<skill-dir>/scripts/check.sh"`.
- Use command-line flags instead of interactive prompts. Document arguments and exit codes in `--help`.
- Limit stdout, prefer JSON for structured results and send actionable errors to stderr.
- Make reruns safe and support `--dry-run` for writes and deletions.
