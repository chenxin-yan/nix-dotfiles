---
name: system-cleanup
description: Find leftover files, Git work and processes on selected machines and remove only approved items.
disable-model-invocation: true
---

# System cleanup

## 1. Survey each machine

State the targets: this machine by default, named hosts, or `all` for hosts
in `modules/hosts/` that answer `ssh <host> true`. Report per machine.

Read the [survey script](scripts/survey.sh) header for row types. Set
`survey` to its absolute path. Save a separate baseline per host using
`bash "$survey"` locally or `ssh "$host" bash -s < "$survey"` remotely.
Use `PATHS` for `dev` and `atlas`. Check `XDG` coverage for data, state
and cache on every host. Rank `USAGE` rows by KiB within each root. Save
stderr separately so `partial` scans identify inaccessible paths. Manually
check what the survey misses, including other `~/.local` entries and old
default roots left after XDG overrides. Record empty checks and gaps.

## 2. Classify every candidate

- **Keep** live, recently used or dotfiles-managed items. This includes
  Nix store links, declared resources and anything collected by
  `modules/features/system/nix-gc.nix`.
- **Ask** about idle items with unique data, missing proof or active sync.
  Check cloud drives, `atlas`, configured sync tools and their ignore files.
  A stale marker alone doesn't prove sync.
- **Remove** only when proven idle and recoverable (regenerable or backed
  up off-machine), subject to the exceptions below and user approval.

Idle means not in use (`live` flag, `ps`, `lsof`) and untouched for seven
days. Use `idle_days` for worktrees, last commit for branches and newest
contained mtime for other paths. Package caches skip only the age test.

### Git checks

Use `git ls-remote` to identify live off-machine refs. Confirm one of
their current commits contains the tip. If needed, fetch the ref with
`git fetch --no-prune --no-tags --refmap= <remote> <ref>` and recheck its ID.
Don't prune or count stale tracking refs as backups. A **merged** PR with
that exact head commit also counts, even for a squash merge. Check every
tip. Ask about open, unmerged or mismatched PRs.

- **Worktrees (`WT`):** require `dirty=0`, tip proof and regenerable ignored
  files (`git status --porcelain --ignored`). Check each initialized
  submodule for edits and unpushed commits; force bypasses these checks.
  Ask about locked trees and those under `$HOME/.*` after inspecting session
  state read-only. Offer to pin stranded detached tips to a branch.
  Use `git worktree remove`; for prunable entries review the entire
  `git worktree prune --dry-run` result before pruning.
- **Branches:** list `git for-each-ref refs/heads` per clone. Keep default
  and checked-out branches. Require tip proof before `git branch -d`.
- **Stashes:** inspect `git stash show --include-untracked --stat 'stash@{N}'`
  for each and ask. Recheck the approved stash ID before dropping each
  entry with `git stash drop 'stash@{N}'`, highest index first.
- **Clones (`REPO`):** check linked trees first. For temporary clones,
  apply worktree checks and verify every local ref and stash, including
  tags and checkpoints, against live remote evidence. Keep deliberate
  checkouts (`dev`, dotfiles, tools) until 90 days idle, then ask.
- **Checkpoint stores:** the survey's depth limit can miss repositories
  inside tool state. Search each candidate tree at full depth for `.git`
  files and directories, and for `HEAD` beside `objects/` and `refs/`.
  Check `git --git-dir="$dir" rev-parse --is-bare-repository` even when
  the directory is named `.git`. For bare stores, inspect refs, detached
  tips and linked worktrees instead of running `git status`. Ask about
  local history or unreadable stores before touching any enclosing path.
- **Orphans:** ask before removal. If the clone moved, offer `git worktree repair`.

### Other checks

- **Build output:** in idle checkouts, compare `git status --porcelain --ignored`
  with build scripts, output declarations and generated manifests. Size
  unfamiliar paths too. Target only ignored outputs reproducible from
  retained sources and lockfiles. Run `git clean -ndX -- <paths>` and stop
  if it selects anything beyond those outputs, especially a parent directory.
  In non-Git scratch copies, verify installed dependencies
  against the lockfile and preserve local packages and patches.
- **Scratch:** inspect owned temp entries, XDG roots, Trash, stray files
  and non-clone directories in `dev`. For large or mixed-use directories,
  repeat `du -k -d 1` on the largest children until you can separate active
  tool data, old experiments and regenerable output. A recent write to one
  child says nothing about its siblings. Check each candidate independently
  for age, liveness and nested Git stores using the checks above. Treat
  notes, plans, patches, reports and results as unique even under a cache
  or scratch path.
- **Caches:** use the package manager's prune or clean command. Look for
  isolated homes and cache overrides inside experiments and tool state.
  Verify the manager resolves each override to the exact target. Ask if
  patched, local or unavailable dependencies might exist only in that cache.
- **Tool state:** ask about sessions, logs, checkpoints, downloads and
  uninstalled tools' files. History may be unique.
- **Processes (`PROC`):** parent PID 1 alone doesn't prove abandonment.
  Keep system services, dotfiles infrastructure, containers and active tool
  servers. Ask about other candidates with purpose and age. Omit raw
  arguments from reports and saved notes; they can contain secrets.
- **Containers:** ask before using the runtime to remove containers, images,
  volumes or VM disks. Stopped VMs can hide data; deleting disks loses it.

## 3. Get approval

Size **remove** and **ask** candidates with `du -sh`. On copy-on-write
filesystems show it as an upper bound alongside `df` free space. Lead with
reclaimable space. Tabulate path, kind, size, proof and command per verdict.
Collapse identical cases with counts. State what's unique or uncertain.
Include a coverage row per host and XDG root: path, scan status, largest
findings, proposed removals and what stays and why. Distinguish no candidates
from an incomplete scan. Count either a parent or its children, never both.

Request approval once: batch **remove** items and group **ask** items by
what would be lost. Wait for explicit decisions.

## 4. Remove and verify

Handle approved items innermost first, in the active turn. Recheck liveness,
tip, dirty state and process identity immediately before acting. Stop on
changed evidence or unexpected refusals and return those items to the user.

Use the owner's normal command. Only use `--force`, `-D` or `rm -rf` when
the approved report named what would be discarded, or Git requires force
solely for verified clean submodules. Use `rmdir` for emptied parents.

Rerun the survey. Compare `df` before and after, list removals and remaining
items with reasons, and suggest one prevention measure per major source.
Update each coverage row with verified removals, including none.
