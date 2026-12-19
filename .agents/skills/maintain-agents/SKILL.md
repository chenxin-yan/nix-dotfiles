---
name: maintain-agents
description: Use when changing or auditing Cyan’s dotfiles agent library, skill placement, Home Manager wiring, provenance or test cases.
---

# Maintain the agent library

Work in `modules/features/agents/`, not the installed links. Use the local `skills/craft/writing-for-agents/SKILL.md` as the authoring standard. Trace shared wiring in `default.nix` and Pi-specific wiring in `pi/default.nix`. Keep dotfiles-only skills in `.agents/skills/`.

## Choose one owner

- Collaboration and approvals → `AGENTS.md`. Link domain guidance under `instructions/`. Home Manager mirrors these paths under `~/.agents/` and links harness entry points to the shared file.
- Project conventions and versions → project config or docs. Mechanically checkable rules → tooling.
- Reusable capability or specialist knowledge → skill. A technique only one skill needs → a reference inside it.

Before adding or keeping a skill, compare it with ordinary prompting under the standing instructions. What failure does it prevent? If an existing skill serves the same need, improve that one. Otherwise test requests on both sides of the distinction.

Group skills by their primary result in `skills/<group>/<name>/`. Home Manager installs them flat by name.

- `meta` — Explain the agent system, investigate its behavior or identify ways to improve it.
- `core` — Independent, cross-domain primitives. They never call other skills. Callers can combine them as needed.
- `multi-agent` — Coordinate agents or consult another model.
- For specialist work, use `craft` for writing (including agent instructions), `engineering` for software development, `git` for version control and delivery, and `ops` for running services.

Outside `core`, name the skill that owns each distinct step and the result you need. Assume sibling skills are installed together. Don’t add fallbacks for missing skills. Handle missing tools, evidence or permissions separately. Avoid cycles. Workflows own sequencing, repetition and completion.

Keep runtime-specific bindings with the harness. Don’t hardcode model names in skills, examples or tests.

## Share instructions

Use a fragment only for identical rules that several personal skills need inline. Put the text in `fragments/<name>.md` and insert `@<name>@` in each `SKILL.md`, as with `@attribution@`. Home Manager expands only personal skill manifests. Keep conditional detail in linked references and distinct approvals in the skill that grants them.

## Track provenance

For personal skills, put `UPSTREAM.toml` beside `SKILL.md`. Use `upstreams = []` for originals. Otherwise group the paths still in use in one `[[upstreams]]` per source and adopted revision:

- `repo` (full clone URL without `.git` or trailing slash), `commit` (40-character SHA), `paths` (nonempty, repo-relative).
- `relation`: `adapted` for text or structure, `inspired` for ideas. `taken`: what stayed and what was omitted.
- `license` (SPDX; `NONE` only for unlicensed inspiration) and `copyright` (exact notice or empty string). Preserve required notices and licenses separately.

Research beyond existing pins when a concrete gap warrants it. Check original sources and licenses; record only what you adopt. Compare pinned and candidate paths, including renames. Keep intentional differences. Update `commit` and `taken` together on adoption, not on review or lockfile refresh. Narrow or remove records as contributions disappear.

## Verify

- Check names, references and attribution. For a fragment change, check every caller. Inspect the rendered manifests for missing text or unresolved placeholders. Run affected cases in `tests/<name>/` against the rendered library with its helpers, using the authoring skill’s testing guide.
- For standing instructions, run `tests/instructions/<name>/usability.json` with the instructions loaded and no skill preselected.
- When the personal catalog changes, check the names and by-name labels in `ask-cyan` against the manifests. Verify shared references in both the checkout and the flat installation.
- Make new sources visible to the Git-backed flake before evaluating Home Manager.
- For wiring changes, check flat installation, collisions with packages or plugins, and global links from an unrelated directory. Report what was verified without activating the host.
