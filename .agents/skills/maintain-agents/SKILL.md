---
name: maintain-agents
description: Use when changing or auditing Cyan’s dotfiles agent library, skill placement, Home Manager wiring or provenance.
---

# Maintain the agent library

Work in `modules/features/agents/`, not the installed links. Use the `writing-for-agents` skill from `skills/craft/writing-for-agents/SKILL.md` for the authoring standard. Trace installation in `default.nix`, model preferences in `_models.nix` and Pi settings in `pi/default.nix`. Keep dotfiles-only skills in `.agents/skills/`.

## Choose one owner

- Collaboration and approvals → `AGENTS.md`. Link domain guidance under `instructions/`. Home Manager mirrors these paths under `~/.agents/` and links harness entry points to the shared file.
- Project conventions and versions → project config or docs. Mechanically checkable rules → tooling.
- Reusable capability or specialist knowledge → skill. A technique only one skill needs → a reference inside it.

Compare each proposed or existing skill with ordinary prompting under the standing instructions. What failure does it prevent?

Group skills by their primary result in `skills/<group>/<name>/`. Home Manager installs them together, flat by name.

- `meta`: Explain the agent system, investigate its behavior or identify ways to improve it.
- `core`: Independent, cross-domain primitives. They never call other skills. Callers can combine them as needed.
- `multi-agent`: Coordinate agents or consult another model.
- For specialist work, use `craft` for writing (including agent instructions), `engineering` for software development, `git` for version control and delivery, and `ops` for running services.

For a handoff, name the skill and the result you need: “Use the `explain` skill to show what changes for whom and why.” State when conditional steps apply and who does delegated work. Don’t turn a mention into a handoff or repeat the other skill’s procedure.

Avoid cycles. Don’t add fallbacks for missing sibling skills. Handle missing tools, evidence or permissions separately.

Keep runtime-specific bindings with the harness. Don’t hardcode model names in skills or examples.

## Share instructions

Use a fragment only for identical rules that several personal skills need inline. Put the text in `fragments/<name>.md` and insert `@<name>@` in each `SKILL.md`, as with `@attribution@`. Home Manager expands only personal skill manifests. Keep distinct approvals in the skill that grants them.

## Track provenance

For personal skills, put `UPSTREAM.toml` beside `SKILL.md`. Use `upstreams = []` for originals. Otherwise group the paths still in use in one `[[upstreams]]` per source and adopted revision:

- `repo` (full clone URL without `.git` or trailing slash), `commit` (40-character SHA), `paths` (nonempty, repo-relative).
- `relation`: `adapted` for text or structure, `inspired` for ideas. `taken`: what stayed and what was omitted.
- `license` (SPDX; `NONE` only for unlicensed inspiration) and `copyright` (exact notice or empty string). Preserve required notices and licenses separately.

Research beyond existing pins when a concrete gap warrants it. Check original sources and licenses; record only what you adopt. Compare pinned and candidate paths, including renames. Keep intentional differences. Update `commit` and `taken` together on adoption, not on review or lockfile refresh. Narrow or remove records as contributions disappear.

## Verify

- Check names, references and attribution. Inspect rendered manifests for missing text or unresolved placeholders. For fragment changes, check every caller.
- Check skill changes against the rendered library. Keep any trial prompts and fixtures in the task workspace, not in the repo.
- For standing instructions, run `tests/instructions/<name>/usability.json` with the instructions loaded and no skill preselected.
- When the personal catalog changes, check the names and by-name labels in `ask-cyan` against the manifests. Check relative links in both the checkout and the flat installation.
- Make new sources visible to the Git-backed flake before evaluating Home Manager.
- For wiring changes, check flat installation, collisions with packages or plugins, and global links from an unrelated directory. Report what was verified without activating the host.
