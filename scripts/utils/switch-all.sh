#!/usr/bin/env bash
# Run from a workstation. Each host builds locally, with its own sudo prompt.
set -euo pipefail

# Also sent over SSH: a machine may not have this script until it fast-forwards.
# Run with errexit so a fetch or checkout failure can never fall back to local HEAD.
prepare() {
  cd -P "$1"
  [ "$(hostname)" = "$2" ] || { echo "Expected host $2, got $(hostname)" >&2; exit 1; }
  [ "$(git rev-parse --show-toplevel)" = "$PWD" ] || { echo "Not a checkout root: $PWD" >&2; exit 1; }
  [ "$(git branch --show-current)" = main ] || { echo "Not on main: $PWD" >&2; exit 1; }
  changes=$(git status --porcelain --untracked-files=normal)
  [ -z "$changes" ] || { printf 'Uncommitted changes in %s:\n%s\n' "$PWD" "$changes" >&2; exit 1; }

  if [ "$(git rev-parse HEAD)" != "$3" ]; then
    git -c url.https://github.com/.insteadOf=git@github.com: fetch --quiet origin main
    git merge --ff-only --no-autostash --no-overwrite-ignore "$3"
    [ "$(git rev-parse HEAD)" = "$3" ] || { echo "Checkout is ahead of $3" >&2; exit 1; }
  fi
}

root=$(cd -P "$(dirname "$0")/../.." && pwd -P)
local_host=$(hostname)
revision=$(git -C "$root" -c url.https://github.com/.insteadOf=git@github.com: \
  ls-remote --exit-code origin refs/heads/main | cut -f1)
[[ "$revision" =~ ^[0-9a-f]{40}$ ]] || { echo "Cannot resolve origin/main" >&2; exit 1; }
printf 'switch-all: origin/main at %s\n' "$revision"
prepare "$root" "$local_host" "$revision"

inventory=$(nix eval --json --no-update-lock-file --no-write-lock-file "$root?rev=$revision#hosts" \
  --apply 'builtins.mapAttrs (_: host: { inherit (host) dotfiles; workstation = host.sshKey != null; })')
jq -e --arg name "$local_host" '.[$name].workstation' <<< "$inventory" >/dev/null \
  || { echo "Run switch-all from a registered workstation" >&2; exit 1; }
jq -e 'keys | all(test("^[a-z0-9]+(-[a-z0-9]+)*$"))' <<< "$inventory" >/dev/null \
  || { echo "Invalid hostname in fleet inventory" >&2; exit 1; }
peers=$(jq -r --arg name "$local_host" 'del(.[$name]) | keys[]' <<< "$inventory")

# Send the command as shell-quoted arguments, not on stdin: sudo needs the terminal.
worker="set -eu
$(declare -f prepare)
prepare \"\$@\"
exec ./scripts/utils/switch.sh --revision \"\$3\""

offline='ssh: connect to host .* port [0-9]+: ((Operation|Connection) timed out|No route to host|Host is down|Network is unreachable)'

switched=0
skipped=0
failed=0
summary=''
for host in "$local_host" $peers; do
  printf '\n==> %s\n' "$host"
  status=0
  error=''
  if [ "$host" = "$local_host" ]; then
    ./scripts/utils/switch.sh --revision "$revision" || status=$?
  else
    path=$(jq -r --arg name "$host" '.[$name].dotfiles' <<< "$inventory")
    command=$(jq -rn '$ARGS.positional | @sh' --args -- bash -lc "$worker" switch-all "$path" "$host" "$revision")
    # With a PTY, remote output (including prompts) goes to stdout. Only classify
    # connection errors, never authentication failures or a mid-switch disconnect.
    {
      error=$(LC_ALL=C ssh -t -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=5 \
        "$host" "$command" 2>&1 >&3) || status=$?
    } 3>&1
    [ -z "$error" ] || printf '%s\n' "$error" >&2
  fi
  if [ "$status" -eq 0 ]; then
    result=switched; switched=$((switched + 1))
  elif [ "$status" -eq 130 ]; then
    exit 130
  elif [ "$status" -eq 255 ] && [[ "$error" =~ $offline ]]; then
    result=unreachable; skipped=$((skipped + 1))
  else
    result=failed; failed=$((failed + 1))
  fi
  summary="$summary  $host: $result
"
done
printf '\n%s%d switched, %d unreachable, %d failed\n' "$summary" "$switched" "$skipped" "$failed"
[ "$failed" -eq 0 ]
