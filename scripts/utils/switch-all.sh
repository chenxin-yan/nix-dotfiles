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
bold='' dim='' reset='' blue='' green='' yellow='' red=''
if [[ -t 1 && ${TERM:-dumb} != dumb && -z ${NO_COLOR:-} ]]; then
  bold=$'\033[1m' dim=$'\033[2m' reset=$'\033[0m'
  blue=$'\033[36m' green=$'\033[32m' yellow=$'\033[33m' red=$'\033[31m'
fi
printf '\n%sFleet switch%s  %sorigin/main @ %.8s%s\n' "$bold" "$reset" "$dim" "$revision" "$reset"
printf '%sChecking checkout and reading fleet inventory…%s\n' "$dim" "$reset"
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

tmp=${TMPDIR:-/tmp}
logs=$(mktemp -d "${tmp%/}/switch-all.XXXXXXXX")
trap 'rm -rf "$logs"' EXIT
cancel() {
  local pid
  for pid in $(jobs -pr); do kill "$pid" 2>/dev/null || :; done
  exit 130
}
trap cancel INT TERM HUP

# Keep one row per host in inventory order, even when builds finish out of order.
hosts=("$local_host")
for host in $peers; do hosts+=("$host"); done
total=${#hosts[@]}
width=12
for host in "${hosts[@]}"; do
  if (( ${#host} > width )); then width=${#host}; fi
done

# Never replay arbitrary log lines or terminal escapes in the live display.
activity() {
  local line pattern="(building|copying path) '/nix/store/[a-z0-9]+-([a-zA-Z0-9._+-]+)"
  line=$(tail -n 1 "$logs/$1" 2>/dev/null) || return 0
  if [[ $line =~ $pattern ]]; then
    printf '%s' "${BASH_REMATCH[2]%.drv}"
  fi
}

row() {
  local i=$1 label=${state[$1]} color icon detail=''
  case "$label" in
    building)
      color=$blue; icon=${frames[$((SECONDS % 4))]}
      detail=$(activity "${hosts[i]}") ;;
    built|switched) color=$green; icon='✓' ;;
    unreachable) color=$yellow; icon='–' ;;
    *) color=$red; icon='✗' ;;
  esac
  printf '  %s%s%s  %-*s  %s%-17s%s' "$color" "$icon" "$reset" "$width" "${hosts[i]}" "$color" "$label" "$reset"
  if [ "$2" = build ]; then
    printf '  %s%02d:%02d  %.*s%s' "$dim" "$((elapsed[i] / 60))" "$((elapsed[i] % 60))" "$((cols - width - 36))" "$detail" "$reset"
  fi
  printf '\n'
}

# Repaint only our own rows. Small terminals and redirected output get plain events.
live=false
if [[ -t 1 && ${TERM:-dumb} != dumb ]]; then
  read -r lines cols <<< "$(stty size 2>/dev/null || :)" || :
  if (( lines > total + 2 && cols > width + 36 )); then live=true; fi
fi
frames=('◐' '◓' '◑' '◒')
log_path=$logs
if $live && [ -n "${TMPDIR:-}" ]; then log_path="\$TMPDIR/${logs##*/}"; fi
printf '%sBuild logs (until exit): %s/<hostname>%s\n\n' "$dim" "$log_path" "$reset"
start=$SECONDS
for i in "${!hosts[@]}"; do
  host=${hosts[i]}
  if ! $live; then printf 'Building %s...\n' "$host"; fi
  run_host "$host" build </dev/null >"$logs/$host" 2>&1 &
  pids[i]=$!
  state[i]=building
done

offline='^ssh: connect to host .* port [0-9]+: ((Operation|Connection) timed out|No route to host|Host is down|Network is unreachable)'
remaining=$total
skipped=0
failed=0
while (( remaining )); do
  for i in "${!hosts[@]}"; do
    [ "${state[i]}" = building ] || continue
    host=${hosts[i]}
    elapsed[i]=$((SECONDS - start))
    # Bash 3.2 lacks wait -n. Only wait for jobs that have already exited.
    if kill -0 "${pids[i]}" 2>/dev/null; then continue; fi
    status=0
    wait "${pids[i]}" || status=$?
    remaining=$((remaining - 1))
    if [ "$status" -eq 0 ]; then
      state[i]=built
    elif [ "$status" -eq 130 ]; then
      cancel
    elif [ "$status" -eq 255 ] && grep -Eq "$offline" "$logs/$host"; then
      state[i]=unreachable
      skipped=$((skipped + 1))
    else
      state[i]='build failed'
      failed=$((failed + 1))
    fi
    if ! $live; then printf '%s: %s\n' "$host" "${state[i]}"; fi
  done

  if $live; then
    printf '\033[2K%sBuild%s  %d/%d finished\n' "$bold" "$reset" "$((total - remaining))" "$total"
    for i in "${!hosts[@]}"; do printf '\033[2K'; row "$i" build; done
  fi
  if (( remaining )); then
    sleep 1
    if $live; then printf '\033[%dA' "$((total + 1))"; fi
  fi
done

# Stop repainting before printing diagnostics or handing the terminal to sudo.
for i in "${!hosts[@]}"; do
  if [ "${state[i]}" = 'build failed' ]; then
    printf '\n%s%s: build failed%s\n' "$red" "${hosts[i]}" "$reset" >&2
    cat "$logs/${hosts[i]}" >&2
  fi
done

ready=$((total - failed - skipped))
current=0
switched=0
for i in "${!hosts[@]}"; do
  [ "${state[i]}" = built ] || continue
  host=${hosts[i]}
  current=$((current + 1))
  printf '\n%sActivate %d/%d%s  %s%s%s\n' "$bold" "$current" "$ready" "$reset" "$blue" "$host" "$reset"
  if (run_host "$host" switch); then
    state[i]=switched
    switched=$((switched + 1))
  else
    if [ "$?" -eq 130 ]; then exit 130; fi
    state[i]='activation failed'
    failed=$((failed + 1))
  fi
done

printf '\n%sFleet summary%s  %s%.8s%s\n' "$bold" "$reset" "$dim" "$revision" "$reset"
for i in "${!hosts[@]}"; do
  if $live; then row "$i" summary; else printf '  %s: %s\n' "${hosts[i]}" "${state[i]}"; fi
done
printf '\n%d switched, %d unreachable, %d failed\n' "$switched" "$skipped" "$failed"
[ "$failed" -eq 0 ]
