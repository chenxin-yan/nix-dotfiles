---
name: upgrade
description: Use when the user wants to find available updates, assess compatibility or upgrade dependencies, tools or locally maintained skills.
---

# Upgrade

Leave project files untouched until the user approves a plan. Use an isolated copy for trial upgrades.

## 1. Find available updates

Check everything in scope: manifests, lockfiles, tools and upstream pins. Compare current versions with available releases or requested targets. Distinguish the newest compatible release from the one upstream recommends. Note version constraints, local edits, completed updates and gaps in coverage.

## 2. Research upstream

Use `research` when available. Compare release notes, migration guides and source between revisions. Check for changes to defaults, interfaces and license terms, including any new obligations. Trace how these changes and any renamed or removed files affect callers.

Separate local customizations from temporary fixes. A closed issue doesn’t prove the fix shipped. Before recommending removal, use `verify` when available to test the target version without the patch or workaround. For each one you keep, say what would make it safe to remove.

## 3. Summarize findings

Include the upstream evidence in one report. By default, use these `##` headings in order:

- **Updates:** Use the exact table header `| Item | Version | Action | Evidence |`. Show current → target in each version cell. Group dependent updates and cite sources.
  - **Adopt** — recommend now.
  - **Defer** — wait for a prerequisite or more evidence.
  - **Avoid** — unsuitable even if all prerequisites are met.
- **Risks:** Flag breaking changes, required migrations and gaps in verification. Omit this section if none apply.

If there are no updates, say so without a table. Stop here for assessments or if nothing remains to apply or verify. For approved changes already applied, run only the outstanding checks in step 5.

## 4. Get approval

If updates need approval, end with **Plan**: what to change, how to check each change and any blocked checks. Ask once: **Approve this plan?** If the user already approved all or part of the plan, proceed only with that work.

## 5. Apply and verify

Recheck what’s changed and keep a way to roll back. Follow the project’s update process. Preserve local customizations. If an update requires work outside the approved plan, pause it and ask for a decision.

Update pins and source records only for revisions you adopt. Remove approved obsolete fixes and their `TODO:` notes together.

Inspect the diff for unintended changes. Use `verify` when available to check resolved versions, integrations and affected behavior. An edited pin doesn’t prove a version is installed.

Include the results in one report. Default to these `##` headings in order: **Changes** (what you applied), **Checks** (what passed or failed) and **Open items** (blocked or unverified work). Skip empty sections.
