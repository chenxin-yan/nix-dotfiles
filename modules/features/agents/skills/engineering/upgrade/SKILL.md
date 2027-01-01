---
name: upgrade
description: Use when the user wants to find available updates, assess compatibility or upgrade dependencies, tools or locally maintained skills.
---

# Upgrade

Use an isolated copy for trials. Leave project files untouched until the user approves a plan. Skip completed steps on resume. If only verification remains, go to step 4.

## 1. Find available updates

Check everything in scope: manifests, lockfiles, tools and upstream pins. Compare current versions with available releases or requested targets. Distinguish the newest compatible release from the one upstream recommends. Note version constraints, local edits, completed updates and gaps in coverage.

## 2. Research upstream

Load the `research` skill to compare release notes, migration guides and source between revisions. Check for changes to defaults, interfaces and license terms, including any new obligations. Trace how these changes and any renamed or removed files affect callers.

Distinguish local customizations from temporary fixes. A closed issue doesn’t prove a fix shipped. Before recommending removal of a workaround, load the `verify` skill to test the target version without it. Give a removal condition for each one you keep.

## 3. Report findings or propose a plan

Skip this report for approved work. If there are no updates, say so without a table and stop. By default, use these `##` headings in order for assessments and proposals:

- **Updates:** Use the exact table header `| Item | Version | Action | Evidence |`. Show current → target in each version cell. Group dependent updates and cite sources.
  - **Adopt**: recommend now.
  - **Defer**: wait for a prerequisite or more evidence.
  - **Avoid**: unsuitable even if all prerequisites are met.
- **Risks:** Flag breaking changes, required migrations and gaps in verification. Omit this section if none apply.
- **Plan:** Omit for assessments. For changes that need approval, state what to change, how to verify it and which checks are blocked. Ask once: **Approve this plan?**

Stop after an assessment or while waiting for approval.

## 4. Apply and verify

Recheck what’s changed and keep a way to roll back. Follow the project’s update process. Preserve local customizations. If an update requires work outside the approved plan, pause it and ask for a decision.

Update pins and source records only for revisions you adopt. Remove approved obsolete fixes and their `TODO:` notes together.

Inspect the diff for unintended changes. Load the `verify` skill to check resolved versions, integrations and affected behavior. An edited pin doesn’t prove a version is installed.

Report results instead of repeating the proposal. By default, use these `##` headings in order and omit empty sections: **Changes** (what you applied), **Checks** (what passed or failed) and **Open items** (blocked or unverified work).
