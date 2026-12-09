---
name: system-cleanup
description: Find the residue agents and tools leave behind on a machine (worktrees, branches, scratch clones, temp files, caches, orphaned processes) and remove what is provably disposable.
disable-model-invocation: true
---

# System cleanup

Agents leave **residue**: worktrees, branches, scratch clones, temp files,
caches and processes that outlive the task that made them. Find all of it on
one machine, prove which of it is **disposable**, and remove that through its
**owner**.

Text after the skill name narrows the run: a host name or `all`, a kind (`worktrees`),
a root, or another idle window.

## Steps

### 1. Pick the machines

This machine, unless the user names others. `all` adds every host in
`modules/hosts/` that answers `ssh <host> true`. Each machine gets its own pass
of steps 2-6 and its own report. Remote commands go to `ssh <host> bash -s` on
stdin: inline arguments split paths that contain spaces.

Done when the machines, kinds and idle window are stated to the user.

### 2. Survey

```bash
bash <skill-dir>/scripts/survey.sh > "${TMPDIR:-/tmp}/system-cleanup-<host>.tsv"
ssh <host> bash -s < <skill-dir>/scripts/survey.sh > "${TMPDIR:-/tmp}/system-cleanup-<host>.tsv"
```

The survey changes nothing; its header explains its lines, and its file is the
baseline for step 6. Walk the kinds of the [residue table](#residue) it has no
line for by hand, sizing the direct children of each place a row names
(`du -sh <dir>/*` in the background: `du` over a whole home runs for many
minutes). Every candidate becomes a row: path, kind, owner.

Done when every survey line is a row, and every kind has rows or the command
that looked and found none.

### 3. Give every row a verdict

Residue is **disposable** when it is both:

- **idle**: not **live**, and untouched for the idle window (7 days by
  default). Live means a process stands in it, runs a file from it or holds
  one open: the `live` flag answers for worktrees, `ps` and `lsof` searched
  for the path answer for the rest. Untouched is `idle_days` for a worktree,
  the last commit date for a branch, and the newest mtime inside any other
  path.
- **recoverable**: every piece of it is regenerable or held off this machine.
  A piece that is neither is **unique**.

Verdicts:

- **remove**: disposable, both halves proven by command output.
- **ask**: idle, but it holds something unique or a half is unproven. Also
  anything in a synced folder (a sync tool's marker in an ancestor, a cloud
  drive, the vault at `$ATLAS_PATH`): removing it removes it on every peer,
  and the ask says so.
- **keep**: not idle, or Nix's to manage. A symlink into `/nix/store` or a
  path the dotfiles declare returns on the next switch; the fix is the
  declaration. The store, old generations, and the `result` links and
  `.direnv` roots in a checkout are collected on the dotfiles' schedule.

Done when every row has a verdict and its proof, and every ask row names the
unique thing or the missing proof.

### 4. Report and get approval

Size the remove and ask rows. Show one table per verdict: path, kind, size,
proof, exact removal command. Collapse rows that share kind, verdict and proof
into one counted line ("146 branches, upstream gone, PR merged"). Lead with
the total reclaimable.

Ask once: the remove rows as one batch, the ask rows grouped by what would be
lost. Removal starts with the answer.

Done when the user has answered for the remove batch and every ask group.

### 5. Remove

Approved rows only, one at a time, through the owner's command, innermost
first: a linked worktree before its clone, the rows inside a directory before
the directory. Right before each removal, prove the verdict again (not live,
same tip commit, same dirty count, same pid running the same command). A row
whose state changed returns to the user.

Use the plain form of every command. A force form (`--force`, `-D`, `rm -rf`)
is for rows whose report line named what the force discards. An owner that
refuses a plain removal has found something the proof missed: return the row
to the user. `rmdir` a parent that a removal left empty.

Done when every approved row is removed or returned with the reason.

### 6. Prove it

Rerun the survey and compare with the baseline. Report disk free before and
after, what was removed, what remains and why, and the **producers**: which
tool or workflow left the most residue, with the fix that stops each at the
source (a cleanup hook, a setting, a dotfiles change).

Done when the report holds all four and one fix per producer.

## Residue

| Kind | Where | Recoverable when | Removal |
| --- | --- | --- | --- |
| Worktree | `WT` lines: the survey follows every clone's worktree list | `dirty=0`, its ignored files are regenerable, and its tip passes [git proof](#git-proof). Ask for a `locked` one, and for one under a hidden directory of `$HOME`: it belongs to the tool that owns the directory, often to a session that tool can resume | `git worktree remove <path>`. `prunable`: `git worktree prune`, once `--dry-run` lists only approved rows |
| Branch | Every clone: `git for-each-ref refs/heads` | Its tip passes git proof and no worktree has it checked out. The default branch is keep | `git branch -d`; `-D` once a merged pull request proved the tip |
| Stash | Clones with `stashes>0` | Ask, with `git stash show --stat` | `git stash drop stash@{N}`, highest N first: a drop renumbers the ones above it |
| Clone | `REPO` lines | In a temp dir it is scratch: recoverable when its checkout passes the worktree test and every branch and stash is recoverable. Any other clone was put there on purpose (`$DEV_PATH/<host>/<owner>/<repo>`, `$DEV_PATH/local`, the dotfiles, a tool's own checkout): keep, or ask once idle for 90 days | `rm -rf`, after its linked worktrees |
| Orphan | `ORPHAN` lines: a worktree whose clone is gone | Ask: git cannot read it. If the clone only moved, `git worktree repair` restores it | `rm -rf` |
| Build output | Ignored directories that an install or build recreates, in a clone or worktree idle beyond the window: `git status --ignored` | Always | `rm -rf` on that directory only |
| Scratch | Temp dirs (`TMP` lines), the cache, data and state directories of `$HOME`, the Trash, stray files in `$HOME`, directories in `$DEV_PATH` that are no clone | It holds only regenerable content. Notes, plans, reports and measurements are unique. Search it for `.git` first: the survey stops 5 levels into `$HOME`, and a clone or worktree inside is a row of its own | `rm -rf`, own files only |
| Cache | A package manager's store or cache | Always, and exempt from the idle window: the owner's prune keeps what is in use | The manager's own prune or clean command: its directory also holds installed tools |
| Tool state | Hidden directories of `$HOME` holding a tool's sessions, logs, checkpoints or downloads, and those of tools no longer installed | Ask: session history is unique | The tool's own command when it has one |
| Process | `PROC` lines; `ppid=1` is a service, or a process whose starter is gone | Plumbing is keep: whatever the OS, the dotfiles or a running container started, and the servers of tools in use. Ask for the rest, with what each serves and since when | `kill <pid>`; a service or session through its manager |
| Container | The installed container runtime: its containers, images and volumes | Ask: volumes hold data | The runtime's own remove and prune commands |

## Git proof

A tip commit is recoverable when either holds:

- A remote off this machine contains it after `git fetch --prune`. Check
  `git remote -v`: a path remote is another local clone and proves nothing.
- A **merged** pull request has it as head commit. Squash merges make
  `unpushed` and `git branch --merged` count merged branches as unmerged, so
  the forge is the witness. One call to its CLI for every pull request of the
  clone (state, head branch, head commit) answers all branches at once; raise
  the page limit, the default returns only the newest few dozen.

Ask when the pull request is open (work in flight), closed unmerged, or its
head differs from the tip (local commits on top).

Two things git will not volunteer:

- A detached worktree has no branch holding its tip, so removing it strands
  the commits. Its tip needs the same proof.
- `dirty` does not count ignored files, and `git worktree remove` deletes
  them. `git status --porcelain --ignored` lists them: a secrets file, a local
  database or a results folder is unique.
