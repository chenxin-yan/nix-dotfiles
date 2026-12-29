---
name: system-cleanup
description: Find leftover files, Git work and processes on selected machines and remove only approved items.
disable-model-invocation: true
---

# System cleanup

Survey first. Don’t prune, delete or stop anything before approval. Keep raw process arguments out of reports and saved notes. They can contain secrets.

## 1. Survey each machine

Use this machine by default, the named hosts, or for `all`, hosts in `modules/hosts/` that answer `ssh <host> true`. Report coverage and unreachable hosts separately.

Set `survey` to the absolute path of [survey.sh](scripts/survey.sh). Run `bash "$survey" --help` for row types. Save a baseline and stderr separately per host: `bash "$survey"` locally or `ssh "$host" bash -s < "$survey"` remotely.

Use `PATHS` for `dev` and `atlas`. Check `XDG` coverage for data, state and cache. Review all `USAGE` rows within each root. Rank by KiB to prioritize inspection, not to exclude small workspaces. Check other `~/.local` entries, `~/.state` if present and old defaults after XDG overrides. Distinguish empty results from missing or partial scans.

## 2. Classify every candidate

- **Keep** live, recently used or dotfiles-managed items, including Nix store links, declared resources and anything collected by `modules/features/system/nix-gc.nix`.
- **Ask** about idle items with unique data, missing proof or active sync. Check cloud drives, `atlas`, configured sync tools and their ignore files. A stale marker alone doesn’t prove sync.
- **Remove** only items proven idle and recoverable (regenerable or backed up off-machine), subject to approval and the checks below.

Idle means not in use (`live`, `ps`, `lsof`) and untouched for seven days. Use `idle_days` for worktrees, last commit for branches and newest contained mtime for other paths. Package caches skip only the age test.

Before classifying or acting, read the applicable checks, including for plans:

- [Git work](references/git.md) for repositories, worktrees, branches, stashes, orphans and any directory that could contain Git history. Check for nested and bare stores at full depth. Never rely on stale tracking refs for backup proof.
- [Files and running resources](references/resources.md) for build outputs, scratch space, caches, tool state, processes and containers.

## 3. Get approval

Size **remove** and **ask** candidates with `du -sh`. On copy-on-write filesystems, report an upper bound alongside `df` free space. Count a parent or its children, never both.

Lead with reclaimable space. Tabulate path, kind, size, proof and command per verdict. Account for every scratch workspace you found with a **Keep**, **Ask** or **Remove** verdict and a reason. Group equivalent cases with counts. State what’s unique or uncertain.

Include a coverage row per host and XDG root: path, inventory status, classification gaps, largest findings, proposed removals and what stays and why. An `ok` inventory does not mean classification is complete. Identify uninspected or unclassified paths and explain the gap. Keep them and any enclosing directory out of removal commands.

Request approval once: batch **remove** items and group **ask** items by what would be lost. Wait for explicit decisions.

## 4. Remove and verify

Handle approved items innermost first, in the active turn. Recheck liveness, tip, dirty state and process identity immediately before acting. Stop on changed evidence or unexpected refusals and return those items to the user.

Use the owner’s normal command. Only use `--force`, `-D` or `rm -rf` when the approved report named what would be discarded, or Git requires force solely for verified clean submodules. Use `rmdir` for emptied parents.

Rerun the survey. Compare `df` before and after, list removals and remaining items with reasons, and suggest one prevention measure per major source. Update each coverage row with verified removals, including none.
