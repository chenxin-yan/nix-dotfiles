---
name: system-cleanup
description: Find residue left behind on a machine (worktrees, branches, scratch clones, temp files, caches, orphaned processes) and remove what is provably disposable.
disable-model-invocation: true
---

# System cleanup

Find **residue** left behind by agents and tools, prove what is **disposable**,
and remove it through its **owner**.

Pass host name(s) or `all` after the skill name; omit for this machine.

## Steps

### 1. Pick machines

This machine unless host names or `all` are given (`all` = every host in
`modules/hosts/` answering `ssh <host> true`). Run steps 2–6 and report per
machine. Send remote commands to `ssh <host> bash -s` on stdin.

Done when target machines are stated.

### 2. Survey

```bash
bash <skill-dir>/scripts/survey.sh > "${TMPDIR:-/tmp}/system-cleanup-<host>.tsv"
ssh <host> bash -s < <skill-dir>/scripts/survey.sh > "${TMPDIR:-/tmp}/system-cleanup-<host>.tsv"
```

Read the script's header for line kinds; `PATHS` gives `dev` and `atlas`.
Hand-walk kinds the survey omits, sizing candidate roots in the background
(`du -sh <dir>/*`; estimate or size by parent root when a clone has dozens of
worktrees). Record OS-blocked paths (e.g. Trash without Full Disk Access) as
unsurveyed.

Done when every survey line and residue kind is accounted for as rows, an
unsurveyed note, or an empty check.

### 3. Verdict every row

Residue is **disposable** when both hold:

- **idle**: not **live** (`live` flag for worktrees; `ps`/`lsof` for the rest)
  and untouched for 7 days (`idle_days` for worktrees, last commit for branches,
  newest mtime inside any other path).
- **recoverable**: regenerable or held off-machine; anything else is **unique**.

Verdicts:

- **remove**: disposable, both halves proven.
- **ask**: idle, but unique, unproven, or in an **actively synced** folder
  (cloud drive, `atlas` from `PATHS`, or a sync marker whose tool is
  installed/configured, respecting its ignore file). Flag abandoned sync
  markers as candidates instead of sync guards.
- **keep**: not idle, or dotfiles-managed (`/nix/store` symlinks, dotfiles
  declarations, and anything `modules/features/system/nix-gc.nix` collects:
  store, generations, `result` links, `.direnv`).

Done when every row has a verdict, proof, and (for `ask`) what is unique or
unproven.

### 4. Report and get approval

Size `remove` and `ask` rows (on CoW filesystems `du` double-counts clones;
report `du` as an upper bound beside `df` free space). Show one table per
verdict (`path`, `kind`, `size`, `proof`, `command`), collapsing identical
kind/verdict/proof into counted lines, leading with total reclaimable.

Ask once: `remove` as one batch, `ask` grouped by what would be lost.

Done when the user answers for the remove batch and every ask group.

### 5. Remove

Approved rows only, innermost first, through the owner's plain command.
Re-prove right before each removal (not live, same tip/dirty count/pid);
return changed rows or unexpected owner refusals to the user. Use force flags
(`--force`, `-D`, `rm -rf`) only when the report named what they discard or
git requires `--force` solely for clean, proven submodules. `rmdir` emptied
parents. Run long loops in the active turn (chunked if needed), not a detached
background job.

Done when every approved row is removed or returned with its reason.

### 6. Prove it

Rerun the survey against the baseline. Report `df` free before/after, what was
removed, what remains and why, and the top **producers** with one source fix
each.

Done when all four and one fix per producer are reported.

## Residue

| Kind         | Where                                                                                      | Recoverable when                                                                                                                                                                                                                                | Removal                                                                                    |
| ------------ | ------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------ |
| Worktree     | `WT` lines (incl. submodules)                                                              | `dirty=0`, regenerable ignored files, passes [git proof](#git-proof). Ask if `locked` or under `$HOME/.*` (check tool state read-only to separate active vs finished sessions). Offer pinning unproven detached tips to a branch before removal | `git worktree remove <path>`; `prunable`: `git worktree prune` after verifying `--dry-run` |
| Branch       | `git for-each-ref refs/heads` per clone                                                    | Passes git proof, not checked out; default branch is keep                                                                                                                                                                                       | `git branch -d` (`-D` once merged PR or remote ref proved tip)                             |
| Stash        | Clones with `stashes>0`                                                                    | Ask with `git stash show --stat`                                                                                                                                                                                                                | `git stash drop stash@{N}` (highest N first)                                               |
| Clone        | `REPO` lines                                                                               | Temp dir: passes worktree test and every local ref/stash passes git proof. Deliberate (`dev` from `PATHS`, dotfiles, tool checkouts): keep, ask at 90d idle                                                                                     | `rm -rf` after linked worktrees                                                            |
| Orphan       | `ORPHAN` lines                                                                             | Ask (`git worktree repair` if clone moved)                                                                                                                                                                                                      | `rm -rf`                                                                                   |
| Build output | Ignored build/install dirs in idle clones/worktrees (`git status --ignored`)               | Always                                                                                                                                                                                                                                          | `rm -rf` on that dir only                                                                  |
| Scratch      | `TMP` lines, `$HOME` cache/data/state, Trash, stray `$HOME` files, non-clone dirs in `dev` | Regenerable only (notes/plans/reports/results are unique). Check for nested `.git` first                                                                                                                                                        | `rm -rf`, own files only                                                                   |
| Cache        | Package manager stores/caches                                                              | Always; exempt from 7d window                                                                                                                                                                                                                   | Manager's prune/clean command                                                              |
| Tool state   | `$HOME/.*` sessions, logs, checkpoints, downloads, or uninstalled tools                    | Ask (session history is unique)                                                                                                                                                                                                                 | Tool's own command if available                                                            |
| Process      | `PROC` lines (`ppid=1`: service or orphan)                                                 | Plumbing (OS, dotfiles, containers, active tool servers) is keep; ask for the rest with purpose and age                                                                                                                                         | `kill <pid>` or service manager                                                            |
| Container    | Installed container runtime (containers, images, volumes, VM disks)                        | Ask (volumes hold data; stopped VMs hide contents and only return host disk when deleted with data)                                                                                                                                             | Runtime's remove/prune/delete commands                                                     |

## Git proof

A tip is recoverable when either holds:

- An off-machine remote contains it after `git fetch --prune` (ignore local path remotes in `git remote -v`).
- A **merged** pull request on the forge has it as head commit (handles squash merges; list all PRs in one CLI call with a raised page limit).

Ask if a PR is open, closed unmerged, or its head differs from the tip.

Git will not volunteer:

- **Detached worktrees**: tip is stranded unless proven or pinned to a local branch.
- **Non-branch refs** (tags, tool checkpoints): check `git rev-list --all --not --remotes` before deleting a clone.
- **Ignored files**: deleted by `git worktree remove` without flagging `dirty`; check `git status --porcelain --ignored` for unique files.
- **Submodules**: `git worktree remove --force` deletes them unchecked; verify each initialized submodule's dirty status and unpushed commits against its remote first.
