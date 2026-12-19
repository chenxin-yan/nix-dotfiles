#!/usr/bin/env bash
# Build on every host in parallel. Only activation gets the terminal for sudo.
set -euo pipefail

# Also sent over SSH: a machine may not have this script until it fast-forwards.
# Run with errexit so a fetch or checkout failure can never fall back to local HEAD.
prepare() {
  local path=$1 host=$2 revision=$3 action=$4 changes
  cd -P "$path"
  [ "$(hostname)" = "$host" ] || { echo "Expected host $host, got $(hostname)" >&2; exit 1; }
  [ "$(git rev-parse --show-toplevel)" = "$PWD" ] || { echo "Not a checkout root: $PWD" >&2; exit 1; }
  [ "$(git branch --show-current)" = main ] || { echo "Not on main: $PWD" >&2; exit 1; }
  changes=$(git status --porcelain --untracked-files=normal)
  [ -z "$changes" ] || { printf 'Uncommitted changes in %s:\n%s\n' "$PWD" "$changes" >&2; exit 1; }

  if [ "$(git rev-parse HEAD)" != "$revision" ]; then
    [ "$action" = build ] || { echo "Checkout moved since build: $PWD" >&2; exit 1; }
    git -c url.https://github.com/.insteadOf=git@github.com: fetch --quiet origin main
    git merge --ff-only --no-autostash --no-overwrite-ignore "$revision"
    [ "$(git rev-parse HEAD)" = "$revision" ] || { echo "Checkout is ahead of $revision" >&2; exit 1; }
  fi
}

root=$(cd -P "$(dirname "$0")/../.." && pwd -P)
local_host=$(hostname)
revision=$(git -C "$root" -c url.https://github.com/.insteadOf=git@github.com: \
  ls-remote --exit-code origin refs/heads/main | cut -f1)
[[ "$revision" =~ ^[0-9a-f]{40}$ ]] || { echo "Cannot resolve origin/main" >&2; exit 1; }
printf 'switch-all: origin/main at %s\n' "$revision"
prepare "$root" "$local_host" "$revision" build

inventory=$(nix eval --json --no-update-lock-file --no-write-lock-file "$root?rev=$revision#hosts" \
  --apply 'builtins.mapAttrs (_: host: { inherit (host) dotfiles; workstation = host.sshKey != null; })')
jq -e --arg name "$local_host" '.[$name].workstation' <<< "$inventory" >/dev/null \
  || { echo "Run switch-all from a registered workstation" >&2; exit 1; }
jq -e 'keys | all(test("^[a-z0-9]+(-[a-z0-9]+)*$"))' <<< "$inventory" >/dev/null \
  || { echo "Invalid hostname in fleet inventory" >&2; exit 1; }
peers=$(jq -r --arg name "$local_host" 'del(.[$name]) | keys[]' <<< "$inventory")

# Recheck the checkout before running its code in either phase. Send the command
# as shell-quoted arguments, not on stdin: activation needs the terminal.
worker="set -eu
$(declare -f prepare)
prepare \"\$@\"
exec ./scripts/utils/switch.sh --revision \"\$3\" \"\$4\""

run_host() {
  local host=$1 action=$2 path command tty=-T
  if [ "$host" = "$local_host" ]; then
    exec bash -c "$worker" switch-all "$root" "$host" "$revision" "$action"
  fi
  path=$(jq -r --arg name "$host" '.[$name].dotfiles' <<< "$inventory") || return 1
  command=$(jq -rn '$ARGS.positional | @sh' --args -- bash -lc "$worker" switch-all "$path" "$host" "$revision" "$action") || return 1
  if [ "$action" = switch ]; then tty=-t; fi
  LC_ALL=C exec ssh "$tty" -o BatchMode=yes -o StrictHostKeyChecking=yes -o ConnectTimeout=5 "$host" "$command"
}

logs=$(mktemp -d "${TMPDIR:-/tmp}/switch-all.XXXXXXXX")
trap 'rm -rf "$logs"' EXIT
cancel() {
  local pid
  for pid in $(jobs -pr); do kill "$pid" 2>/dev/null || :; done
  exit 130
}
trap cancel INT TERM HUP

# Keep build output separate so concurrent jobs cannot interleave diagnostics.
printf 'Build logs (until exit): %s/<hostname>\n' "$logs"
pids=()
for host in "$local_host" $peers; do
  printf 'Building %s...\n' "$host"
  run_host "$host" build </dev/null >"$logs/$host" 2>&1 &
  pids+=("$!")
done

offline='^ssh: connect to host .* port [0-9]+: ((Operation|Connection) timed out|No route to host|Host is down|Network is unreachable)'
ready=''
summary=''
switched=0
skipped=0
failed=0
i=0
for host in "$local_host" $peers; do
  status=0
  wait "${pids[$i]}" || status=$?
  i=$((i + 1))
  if [ "$status" -eq 0 ]; then
    printf 'Built %s\n' "$host"
    ready="$ready $host"
  elif [ "$status" -eq 130 ]; then
    cancel
  elif [ "$status" -eq 255 ] && grep -Eq "$offline" "$logs/$host"; then
    printf 'Skipping %s (unreachable)\n' "$host"
    summary="$summary  $host: unreachable\n"
    skipped=$((skipped + 1))
  else
    printf '\n==> %s: build failed\n' "$host" >&2
    cat "$logs/$host" >&2
    summary="$summary  $host: build failed\n"
    failed=$((failed + 1))
  fi
done

for host in $ready; do
  printf '\n==> Activating %s\n' "$host"
  if (run_host "$host" switch); then
    summary="$summary  $host: switched\n"
    switched=$((switched + 1))
  else
    if [ "$?" -eq 130 ]; then exit 130; fi
    summary="$summary  $host: activation failed\n"
    failed=$((failed + 1))
  fi
done
printf '\n%b%d switched, %d unreachable, %d failed\n' "$summary" "$switched" "$skipped" "$failed"
[ "$failed" -eq 0 ]
