---
name: update-dotfiles
description: Run just update, trace upstream bumps against repo anchors and workarounds, apply approved changes, and verify across hosts.
disable-model-invocation: true
---

# Update dotfiles

An update produces **bumps** (moved inputs, bumped packages, newer pinned
releases). Trace every bump against the **anchors** in `modules/` (configs,
wrappers, units, overrides, tracked comments), back each verdict with
**proof**, apply approved edits, and verify across hosts.

Text after the skill name narrows the run (`just update <inputs>`).

## Steps

### 1. Snapshot and update

Note any dirty paths from `git status --short` so pre-existing work stays
untouched. Capture before and after, then diff:

```bash
dir="${TMPDIR:-/tmp}/update-dotfiles-$$"
bash <skill-dir>/scripts/snapshot.sh capture "$dir/before.json"
just update [INPUTS]
bash <skill-dir>/scripts/snapshot.sh capture "$dir/after.json"
bash <skill-dir>/scripts/snapshot.sh diff "$dir/before.json" "$dir/after.json" > "$dir/diff.tsv"
```

The script's header defines every line kind. If `just update` or post-update
capture fails, keep the failure on the ledger for Step 3.

Done when `diff.tsv` exists and the scope plus any pre-existing dirty files are
stated to the user.

### 2. Build the ledger

Assemble one investigation ledger from two sources:

1. Every row in `diff.tsv`, excluding `INPUT_PINNED` outside a narrowed scope
   and `PKG_*` rows whose package has no **anchor** in `modules/` (only listed
   in `packages` with no local config, wrapper, unit, override, or comment).
2. Tracked workarounds and recheck notes in `modules/` whose upstream moved:
   ```bash
   git grep -niE 'TODO|FIXME|recheck|workaround|drop once|remove once|switch to it once|issues/|pull/|merge_requests' -- modules/
   ```

Done when every row from both sources is on the ledger or explicitly filtered
as an unanchored leaf package.

### 3. Investigate with proof

Work through the ledger using [Lenses](#lenses); parallelize independent items.
**Proof** comes from `diff -rq <old_path> <new_path>` when both store paths
exist locally, `gh api repos/<owner>/<repo>/compare/<old_rev>...<new_rev>`,
upstream release notes for bumped package versions, or the file inside the new
locked store path (`nix flake prefetch-inputs` realizes unfetched inputs).

Two rules:

- **Locked rev, not upstream HEAD.** A closed issue or merged PR is half the
  proof for **retire**; confirm the fix is present in the new locked store path
  or bumped package version.
- **Anchor-first on high-churn inputs.** For package sets and large module
  frameworks, investigate through our anchors rather than reading the raw
  commit log.

Assign every ledger item a [verdict](#verdicts).

Done when every ledger item has a verdict backed by a store path, diff,
commit/PR/release URL, or command output.

### 4. Report and get approval

Lead with counts (inputs moved, pins checked, anchored packages bumped,
warnings/errors). Show one table per actionable verdict (`fix`, `retire`,
`adopt`):

| Target | Upstream cause | Proposed change | Caveat / risk |

Add a short `watch` note if any exist, and collapse `no-op` items into one
summary line. Ask once: accept all, pick specific rows, or keep only the
lockfile bump.

Done when the user has answered for every actionable verdict group.

### 5. Apply approved changes

Apply approved rows only:

- After editing `flake-file.inputs`, run `just update <input>` for a changed
  URL/tag or `just write-flake` for a removed input so `flake.nix` and
  `flake.lock` stay in sync.
- Track added or deleted files (`git add -N` / `git rm`) so the git-backed
  flake sees the exact working tree.
- Run `just fmt` if any `.nix` file changed.

Done when every approved row is applied, `flake.nix` matches
`flake-file.inputs`, and `just fmt` is clean.

### 6. Verify across hosts

Run in order (`<sys>` from `nix eval --raw --impure --expr builtins.currentSystem`;
`<kind>` is `darwinConfigurations` for `*-darwin`, `nixosConfigurations` for
`*-linux`):

1. **Flake checks** for `<sys>`:
   ```bash
   nix eval --no-update-lock-file --json ".#checks.<sys>" --apply builtins.attrNames \
     | jq -r --arg s "<sys>" '.[] | ".#checks.\($s).\(.)"' \
     | xargs nix build --no-link --no-update-lock-file --no-write-lock-file
   ```
2. **Post-edit snapshot** (`snapshot.sh capture "$dir/verified.json"`): confirm
   zero `error` entries and only expected warnings.
3. **Native-arch hosts** (hosts in `.#hosts` matching `<sys>`): build
   `.#<kind>.<host>.config.system.build.toplevel` with
   `--no-link --no-update-lock-file --no-write-lock-file` (evaluates assertions
   too; full build for this host, `--dry-run` for siblings).
4. **Foreign-arch hosts** (cross-arch IFD blocks local `toplevel`/`assertions`):
   probe `ssh -o BatchMode=yes -o ConnectTimeout=5 <host> true`. For each
   reachable host, dry-build the tracked working tree in a remote temp dir:
   ```bash
   COPYFILE_DISABLE=1 git ls-files | tar -czf - -T - | ssh <host> '
     set -euo pipefail
     d=$(mktemp -d); trap "rm -rf \"$d\"" EXIT
     tar -xzf - -C "$d"
     nix build --dry-run --no-update-lock-file --no-write-lock-file \
       "path:$d#<kind>.<host>.config.system.build.toplevel"
   '
   ```
   Report unreachable hosts as skipped alongside step 2's eval status.

Stop before `git commit` and `just switch`, closing with the verification
summary so the user can review `git diff`, commit, and switch.

Done when local checks and native builds pass (or failures are surfaced), every
host in `.#hosts` has a stated verification status, and neither `git commit`
nor `just switch` has been run.

## Lenses

| Ledger item | Where to look | What to check |
| --- | --- | --- |
| `EVAL_ERROR`, `WARN_*` | Error trace, declaring module, new locked input source | Renamed/removed options, type changes, version drift |
| Tracked workaround (`TODO` / issue / PR / `recheck`) | Upstream issue/PR via `gh`, then the **new locked store path** | Fix present in locked rev (`retire`); changed experimental/undocumented hook (`fix`) |
| Anchored `PKG_*` | Upstream releases/changelog (`old_ver..new_ver`) and our config/wrapper files | Config/schema migrations, renamed keys/flags, new native options replacing wrappers |
| Flake module input | Store diff or `gh api` compare scoped to imported modules/options | Deprecations, breaking changes, simpler upstream options |
| Non-flake / asset / skill / package input | Store diff or `gh api` compare and referencing module | Broken/renamed paths (`fix`), new skills or capabilities (`adopt`), version drift |
| `INPUT_PINNED` | `gh api repos/<owner>/<repo>/releases/latest` (or tags) and release notes | Newer stable release and its migration notes (`adopt`) |

## Verdicts

- **fix**: breakage, warning, or upstream config/schema migration required for compatibility.
- **retire**: tracked workaround, override, or helper input proven resolved in the new locked store path.
- **adopt**: new upstream option, skill, capability, or newer tag on a pinned input worth taking.
- **watch**: upstream drift or upcoming deprecation with no edit warranted yet.
- **no-op**: checked and proven unaffected.
