---
name: update-dotfiles
description: Update flake inputs, check upstream changes against local config, and verify approved edits across hosts.
disable-model-invocation: true
---

# Update dotfiles

## 1. Capture the change

Report the requested inputs (default: all) and `git status --short`. Protect
existing work. From the repo root, set `snapshot` to the absolute path of
[snapshot.sh](scripts/snapshot.sh). Its header defines the TSV rows. Replace
`[INPUTS]` with the names after the skill command or omit it for all inputs.

```bash
dir=$(mktemp -d) || exit 1
bash "$snapshot" capture "$dir/before.json" || exit 1
just update [INPUTS]
bash "$snapshot" capture "$dir/after.json"
bash "$snapshot" diff "$dir/before.json" "$dir/after.json" > "$dir/diff.tsv"
```

Record any update or capture failure;
if the comparison is incomplete, report the gap rather than assuming no changes.

## 2. Check each change

Account for each TSV row. Exclude only out-of-scope `INPUT_PINNED` rows
and `PKG_*` packages merely listed in `modules/` without local config,
wrapper, unit, override or comment. Include recheck notes and workarounds
whose upstream moved:

```bash
git grep -niE 'TODO|FIXME|recheck|workaround|drop once|remove once|switch to it once|issues/|pull/|merge_requests' -- modules/
```

Investigate independent items in parallel. Start with our usage, especially
for large inputs. Cite command output, a locked store path, a diff or an
upstream URL for each verdict.

- **Errors and warnings:** trace the declaring module to changed options,
  types or versions.
- **Packages and pins:** check release notes for migrations, flags and native
  replacements. For pins, compare the latest stable release or tag.
- **Inputs:** compare imported options, asset paths and capabilities with
  `diff -rq <old_path> <new_path>` or
  `gh api repos/<owner>/<repo>/compare/<old_rev>...<new_rev>`.
- **Workarounds:** check the issue or PR, then verify the fix or changed
  hook in the newly locked source or package. A merge at HEAD isn't proof.

## 3. Get approval and apply

Lead with counts of moved inputs, pins checked, changed local packages,
warnings and errors. Show a table per action with target, upstream cause,
proposed edit and risk:

- **fix:** breakage, warnings or required migrations.
- **retire:** workarounds or overrides proven unnecessary at the locked version.
- **adopt:** useful new options, skills or stable releases.

Note upcoming changes (**watch**) and summarize unaffected items (**no-op**).
Ask once: all actions, selected rows or just the lockfile bump. Wait for
approval and apply only selected edits.

After changing `flake-file.inputs`, run `just update <input>` for a new URL
or tag, or `just write-flake` for a removal. Keep `flake.nix` and `flake.lock`
in sync. Use `git add -N` or `git rm` for added or deleted files so the flake
sees them. Run `just fmt` if any `.nix` file changed.

## 4. Verify every host

Build local checks, then confirm the final snapshot has no host errors and
only expected warnings:

```bash
sys=$(nix eval --raw --impure --expr builtins.currentSystem)
nix eval --no-update-lock-file --json ".#checks.$sys" --apply builtins.attrNames \
  | jq -r --arg s "$sys" '.[] | ".#checks.\($s).\(.)"' \
  | xargs nix build --no-link --no-update-lock-file --no-write-lock-file
bash "$snapshot" capture "$dir/verified.json"
```

For each `.#hosts` entry, use `darwinConfigurations` for Darwin and
`nixosConfigurations` for Linux. Substitute `<kind>` and `<host>` below.

- **Same system as `$sys`:** build this host fully. Add `--dry-run` for siblings.

  ```bash
  nix build --no-link --no-update-lock-file --no-write-lock-file \
    ".#<kind>.<host>.config.system.build.toplevel"
  ```
- **Other systems:** cross-platform evaluation can fail locally. Probe with
  `ssh -o BatchMode=yes -o ConnectTimeout=5 <host> true`. For each reachable
  host, dry-build the tracked worktree remotely:

  ```bash
  git ls-files | COPYFILE_DISABLE=1 tar -czf - -T - | ssh <host> '
    set -euo pipefail
    d=$(mktemp -d); trap "rm -rf \"$d\"" EXIT
    tar -xzf - -C "$d"
    nix build --dry-run --no-update-lock-file --no-write-lock-file \
      "path:$d#<kind>.<host>.config.system.build.toplevel"
  '
  ```

Report check results and each host's evaluation and build status, including
failures and unreachable hosts. Leave `git diff` for review. Do not commit
or run `just switch`.
