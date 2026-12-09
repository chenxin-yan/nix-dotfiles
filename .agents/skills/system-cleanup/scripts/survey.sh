#!/usr/bin/env bash
# Read-only residue survey for the system-cleanup skill: one tab-separated
# line per candidate. Sticks to what macOS and Linux share, so the same file
# surveys a remote machine:  ssh <host> bash -s < survey.sh
#
# Line kinds:
#   MACHINE    host, OS, uptime, free disk
#   REPO       clone, with counts for branches, gone/no upstream, stashes
#   WT         worktree of the REPO above; `primary` is the clone itself
#   ORPHAN     checkout whose owning repo is gone
#   TMP        own entries in a temp dir, and how many are older than 7 days
#   PROC       own process running for over a day: pid, parent pid, age
set -u
# Keep `git status` from rewriting the index: the survey must leave no trace,
# and index mtime is half of idle_days.
export GIT_OPTIONAL_LOCKS=0

user=$(id -un)
now=$(date +%s)
mtime() { stat -c %Y "$1" 2>/dev/null || stat -f %m "$1" 2>/dev/null || echo 0; }

printf 'MACHINE\t%s\t%s\t%s\t%s\n' "$(hostname)" "$(uname -s)" \
  "$(uptime | sed 's/^ *//; s/,.*//')" \
  "$(df -Ph "$HOME" | awk 'END { print $4 " free, " $5 " used" }')"

# Where every own process stands and what it runs: a worktree that one
# stands in, or runs a file from, is live.
if [ -d /proc/self ]; then
  cwds=$(for p in /proc/[0-9]*; do readlink "$p/cwd" 2>/dev/null; done | sort -u)
else
  cwds=$(lsof -a -d cwd -u "$user" -Fn 2>/dev/null | sed -n 's/^n//p' | sort -u)
fi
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
    # Last commit, checkout or staging, whichever is newest.
    for t in "$gitdir/HEAD" "$gitdir/logs/HEAD" "$gitdir/index"; do
      t=$(mtime "$t")
      [ "$t" -gt "$newest" ] && newest=$t
    done
    idle=$(((now - newest) / 86400))
    printf '%s\n' "$in_use" | grep -qF "$w/" && flags="$flags,live"
  fi
  printf 'WT\t%s\t%s\tdirty=%s\tunpushed=%s\tidle_days=%s\t%s\n' \
    "$w" "$b" "$dirty" "${unpushed:--}" "$idle" "${flags#,}"
}

repo() {
  local r=$1 w='' b='' flags='' first=,primary refs line
  # Test fixtures leave `.git` directories that are no repository at all.
  git -C "$r" rev-parse --git-dir >/dev/null 2>&1 || return 0
  refs=$(git -C "$r" for-each-ref --format='%(upstream)|%(upstream:track)' refs/heads)
  printf 'REPO\t%s\tbranches=%s\tgone=%s\tno_upstream=%s\tstashes=%s\n' "$r" \
    "$(printf '%s' "$refs" | grep -c .)" \
    "$(printf '%s' "$refs" | grep -c '|\[gone\]$')" \
    "$(printf '%s' "$refs" | grep -c '^|')" \
    "$(git -C "$r" stash list 2>/dev/null | wc -l | tr -d ' ')"
  # Porcelain records end on a blank line; the echo closes the last one.
  { git -C "$r" worktree list --porcelain; echo; } | while IFS= read -r line; do
    case $line in
      worktree\ *)
        w=${line#worktree } b=detached flags=$first
        first=''
        ;;
      branch\ *) b=${line#branch refs/heads/} ;;
      locked*) flags="$flags,locked" ;;
      prunable*) flags="$flags,prunable" ;;
      '') [ -n "$w" ] && wt_line; w='' ;;
    esac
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
  find "${DEV_PATH:-$HOME/dev}" /tmp/ ${TMPDIR:+"$TMPDIR"} -maxdepth 8 \
    -name .git -print -prune
} 2>/dev/null | sort -u | while IFS= read -r g; do
  d=$(dirname "$g")
  if [ -d "$g" ]; then
    repo "$d"
  elif grep -q '^gitdir:' "$g" && ! git -C "$d" rev-parse --git-dir >/dev/null 2>&1; then
    printf 'ORPHAN\t%s\t%s\n' "$d" "$(head -1 "$g")"
  fi
done

for d in /tmp/ ${TMPDIR:+"$TMPDIR"} "$HOME/tmp"; do
  [ -d "$d" ] || continue
  [ "$d" = /tmp ] && continue # TMPDIR pointing at /tmp: already counted
  printf 'TMP\t%s\tentries=%s\tolder_7d=%s\n' "$d" \
    "$(find "$d" -mindepth 1 -maxdepth 1 -user "$user" 2>/dev/null | wc -l | tr -d ' ')" \
    "$(find "$d" -mindepth 1 -maxdepth 1 -user "$user" -mtime +6 2>/dev/null | wc -l | tr -d ' ')"
done

# etime carries a day field ("12-03:04:05") only past 24 hours. System and
# app-bundle paths are skipped: macOS keeps hundreds of those alive for weeks.
# Parent pid 1: a service, or a process whose starter is gone.
ps -ww -u "$user" -o pid=,ppid=,etime=,args= |
  awk '$3 ~ /-/ && $4 !~ /^\/(System|Applications|Library|usr\/(libexec|sbin))\// {
    printf "PROC\t%s\tppid=%s\t%s\t%s\n", $1, $2, $3, substr($0, index($0, $4), 240) }'
exit 0
