#!/usr/bin/env bash
if [ "$#" -eq 1 ] && [ "$1" = --help ]; then
  cat <<'HELP'
Usage: bash survey.sh [--help]
       ssh <host> bash -s < survey.sh

With no arguments, run a read-only survey and print tab-separated rows.
Exit 0 for help or a completed survey, including partial coverage.
Check XDG status and stderr for gaps. Invalid arguments exit 2.

Line kinds:
  MACHINE    host, OS, uptime, free disk
  PATHS      resolved dev and atlas roots from the machine's environment
  REPO       clone (or submodule with linked worktrees), with branch/stash counts
  WT         worktree of the REPO above; `primary` is the clone itself
  ORPHAN     checkout whose owning repo is gone
  XDG        kind, resolved root, coverage (ok, empty, missing or partial)
  USAGE      kind, KiB, top-level path within that root (not a removal verdict)
  TMP        own entries in a temp dir, and how many are older than 7 days
  PROC       own process running for over a day: pid, parent pid, age, executable name
HELP
  exit 0
elif [ "$#" -ne 0 ]; then
  printf '%s\n' 'Usage: bash survey.sh [--help]' >&2
  exit 2
fi

# Keep `git status` from rewriting the index: the survey must leave no trace,
# and index mtime is half of idle_days.
export GIT_OPTIONAL_LOCKS=0

user=$(id -un)
# Load Home Manager session variables (DEV_PATH, ATLAS_PATH) in non-login shells
# before enabling `set -u`, since profile scripts may reference unset variables.
for f in \
  "/etc/profiles/per-user/$user/etc/profile.d/hm-session-vars.sh" \
  "$HOME/.nix-profile/etc/profile.d/hm-session-vars.sh" \
  "$HOME/.local/state/nix/profiles/home-manager/home-path/etc/profile.d/hm-session-vars.sh"; do
  [ -r "$f" ] && . "$f" && break
done

set -u
idle_days=7

dev_root=${DEV_PATH:-}
[ -z "$dev_root" ] && [ -d "$HOME/dev" ] && dev_root="$HOME/dev"
atlas_root=${ATLAS_PATH:-}

now=$(date +%s)
mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }

printf 'MACHINE\t%s\t%s\t%s\t%s\n' "$(hostname)" "$(uname -s)" \
  "$(uptime | sed 's/^ *//; s/,.*//')" \
  "$(df -Ph "$HOME" | awk 'END { print $4 " free, " $5 " used" }')"
printf 'PATHS\tdev=%s\tatlas=%s\n' "${dev_root:--}" "${atlas_root:--}"

# Where every own process stands and what it runs: a worktree that one
# stands in, or runs a file from, is live.
if [ -d /proc/self ]; then
  cwds=$(for p in /proc/[0-9]*; do readlink "$p/cwd" 2>/dev/null; done | sort -u)
else
  cwds=$(lsof -a -d cwd -u "$user" -Fn 2>/dev/null | sed -n 's/^n//p' | sort -u)
fi
# Arguments can identify scripts in a worktree. Use them only for matching, never in survey rows.
in_use=$(
  printf '%s\n' "$cwds" | sed 's|$|/|'
  ps -ww -u "$user" -o args=
)

wt_line() {
  local dirty=- unpushed=- idle=- gitdir out t newest=0
  gitdir=$(git -C "$w" rev-parse --absolute-git-dir 2>/dev/null)
  if [ -z "$gitdir" ]; then
    case $flags in *prunable*) ;; *) flags="$flags,missing" ;; esac
  else
    # A failed status must not read as a clean tree.
    if out=$(git -C "$w" status --porcelain 2>/dev/null); then
      dirty=$(printf '%s' "$out" | grep -c .)
    fi
    # Upper bound: a squash-merged branch still counts its commits here.
    unpushed=$(git -C "$w" rev-list --count HEAD --not --remotes 2>/dev/null)
    # HEAD and index only: git gc / reflog expiry rewrites logs/HEAD across all worktrees at once.
    for t in "$gitdir/HEAD" "$gitdir/index"; do
      t=$(mtime "$t")
      [ "$t" -gt "$newest" ] && newest=$t
    done
    # Unknown mtime must not look like inactivity since the Unix epoch.
    [ "$newest" -gt 0 ] && idle=$(((now - newest) / 86400))
    printf '%s\n' "$in_use" | grep -qF "$w/" && flags="$flags,live"
  fi
  printf 'WT\t%s\t%s\tdirty=%s\tunpushed=%s\tidle_days=%s\t%s\n' \
    "$w" "$b" "$dirty" "${unpushed:--}" "$idle" "${flags#,}"
}

emit_repo() {
  local gd=$1 display=$2 w='' b='' flags='' first=,primary refs stashes_out wt_out line
  local branches=- gone=- no_upstream=- stashes=-
  if refs=$(git --git-dir="$gd" for-each-ref --format='%(upstream)|%(upstream:track)' refs/heads 2>/dev/null); then
    branches=$(printf '%s' "$refs" | grep -c .)
    gone=$(printf '%s' "$refs" | grep -c '|\[gone\]$')
    no_upstream=$(printf '%s' "$refs" | grep -c '^|')
  else
    printf 'Failed to list refs for %s\n' "$display" >&2
  fi
  if stashes_out=$(git --git-dir="$gd" stash list 2>/dev/null); then
    stashes=$(printf '%s' "$stashes_out" | grep -c .)
  else
    printf 'Failed to list stashes for %s\n' "$display" >&2
  fi
  printf 'REPO\t%s\tbranches=%s\tgone=%s\tno_upstream=%s\tstashes=%s\n' "$display" \
    "$branches" "$gone" "$no_upstream" "$stashes"
  if ! wt_out=$(git --git-dir="$gd" worktree list --porcelain 2>/dev/null); then
    printf 'Failed to list worktrees for %s\n' "$display" >&2
    return 0
  fi
  # Porcelain records end on a blank line; the trailing newline closes the last one.
  { printf '%s\n\n' "$wt_out"; } | while IFS= read -r line; do
    case $line in
      worktree\ *)
        w=${line#worktree } b=detached flags=$first
        # Submodule gitdirs report the gitdir itself as the primary entry.
        [ -n "$first" ] && [ "$w" = "$gd" ] && w=$display
        first=''
        ;;
      branch\ *) b=${line#branch refs/heads/} ;;
      locked*) flags="$flags,locked" ;;
      prunable*) flags="$flags,prunable" ;;
      '') [ -n "$w" ] && wt_line; w='' ;;
    esac
  done
}

repo() {
  local r=$1 gd sub_wd sub_gd cw sub_wt
  # Test fixtures leave `.git` directories that are no repository at all.
  gd=$(git -C "$r" rev-parse --absolute-git-dir 2>/dev/null) || return 0
  emit_repo "$gd" "$r"
  # Submodules keep their gitdirs under .git/modules, pruned by the outer find.
  [ -d "$gd/modules" ] || return 0
  find "$gd/modules" -type d -name worktrees 2>/dev/null | sort | while IFS= read -r sub_wd; do
    [ -n "$(ls -A "$sub_wd" 2>/dev/null)" ] || continue
    sub_gd=$(dirname "$sub_wd")
    cw=$(git --git-dir="$sub_gd" config --get core.worktree 2>/dev/null)
    sub_wt=''
    [ -n "$cw" ] && sub_wt=$(cd "$sub_gd" && cd "$cw" 2>/dev/null && pwd)
    emit_repo "$sub_gd" "${sub_wt:-$sub_gd}"
  done
}

# A `.git` directory is a clone; a `.git` file is a linked worktree or a
# submodule, already reported under its clone unless that clone is gone.
# The dev root and temp dirs are searched deep. The rest of home stops 5
# levels down: deeper lie package stores and tool snapshots, thousands of
# directories with no work of mine in them.
{
  find "$HOME" -maxdepth 5 \( -name Library -o -name .Trash \) -prune \
    -o -name .git -print -prune
  find ${dev_root:+"$dev_root"} /tmp/ ${TMPDIR:+"$TMPDIR"} -maxdepth 8 \
    -name .git -print -prune
} 2>/dev/null | sort -u | while IFS= read -r g; do
  d=$(dirname "$g")
  if [ -L "$g" ] || { [ ! -d "$g" ] && [ ! -f "$g" ]; }; then
    printf 'Skipped unsupported Git entry: %s\n' "$g" >&2
  elif [ -d "$g" ]; then
    repo "$d"
  elif grep -q '^gitdir:' "$g" && ! git -C "$d" rev-parse --git-dir >/dev/null 2>&1; then
    printf 'ORPHAN\t%s\t%s\n' "$d" "$(head -1 "$g")"
  fi
done

xdg_inventory() {
  local kind=$1 root=$2 status=ok entries=''
  # XDG overrides must be absolute, including in non-login SSH sessions.
  case $root in /*) ;; *) root=$HOME/$3 ;; esac
  if [ ! -e "$root" ]; then
    status=missing
  elif [ ! -d "$root" ]; then
    status=partial
  elif ! entries=$(find -H "$root" -mindepth 1 -maxdepth 1 -exec du -sk {} +); then
    status=partial
  elif [ -z "$entries" ]; then
    status=empty
  fi
  printf 'XDG\t%s\t%s\t%s\n' "$kind" "$root" "$status"
  if [ -n "$entries" ]; then
    printf '%s\n' "$entries" | awk -v kind="$kind" '{print "USAGE\t" kind "\t" $0}'
  fi
}

xdg_inventory data "${XDG_DATA_HOME:-}" .local/share
xdg_inventory state "${XDG_STATE_HOME:-}" .local/state
xdg_inventory cache "${XDG_CACHE_HOME:-}" .cache

tmp_dirs=(/tmp/)
[ -n "${TMPDIR:-}" ] && [ "${TMPDIR%/}" != /tmp ] && tmp_dirs+=("$TMPDIR")
tmp_dirs+=("$HOME/tmp")
for d in "${tmp_dirs[@]}"; do
  [ -d "$d" ] || continue
  entries=-
  older=-
  if tmp_out=$(find "$d" -mindepth 1 -maxdepth 1 -user "$user" 2>/dev/null); then
    entries=$(printf '%s' "$tmp_out" | grep -c .)
  else
    printf 'Partial temp scan for %s\n' "$d" >&2
  fi
  if tmp_old=$(find "$d" -mindepth 1 -maxdepth 1 -user "$user" -mtime +"$((idle_days - 1))" 2>/dev/null); then
    older=$(printf '%s' "$tmp_old" | grep -c .)
  else
    printf 'Partial aged temp scan for %s\n' "$d" >&2
  fi
  printf 'TMP\t%s\tentries=%s\tolder_%sd=%s\n' "$d" "$entries" "$idle_days" "$older"
done

# etime carries a day field ("12-03:04:05") only past 24 hours. System and
# app-bundle paths are skipped: macOS keeps hundreds of those alive for weeks.
# Parent pid 1: a service, or a process whose starter is gone.
ps -ww -u "$user" -o pid=,ppid=,etime=,comm= |
  awk '$3 ~ /-/ && $4 !~ /^\/(System|Applications|Library|usr\/(libexec|sbin))\// {
    name = $4
    for (i = 5; i <= NF; i++) name = name " " $i
    sub(/^.*\//, "", name)
    printf "PROC\t%s\tppid=%s\t%s\t%s\n", $1, $2, $3, name
  }'
exit 0
