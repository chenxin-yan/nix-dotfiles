#!/usr/bin/env bash
# Pull, then activate this machine's registered configuration with nh.
#
# Usage: ./scripts/utils/switch.sh [TARGET]
#   (none)  The local hostname must be a target registered in modules/hosts/.
#   TARGET  One-time explicit bootstrap for a machine not yet named after its
#           target. Platform, login, UID and checkout checks still apply.
#
# The machine inventory lives only in the flake (`hosts` output); this script
# reads it with `nix eval` and never carries its own host table.
# Keep this runnable by macOS /bin/bash 3.2: no mapfile, arrays or ${var,,}.

set -euo pipefail

die() {
  printf 'switch: %s\n' "$*" >&2
  exit 1
}

# switch-all has already updated the checkout. Never pull past its pinned commit.
revision=''
action=switch
if [ "${1:-}" = --revision ]; then
  revision=${2:-}
  [[ "$revision" =~ ^[0-9a-f]{40}$ ]] || die "invalid fleet revision"
  action=${3-switch}
  case "$action" in build|switch) ;; *) die "invalid fleet action" ;; esac
  [ "$#" -le 3 ] || die "usage: switch.sh --revision REV [build|switch]"
  shift "$#"
fi
[ $# -le 1 ] || die "usage: switch.sh [TARGET]"

root="$(cd -P "$(dirname "$0")/../.." && pwd -P)"

command -v nix >/dev/null || die "nix not found"
command -v nh >/dev/null || die "nh not found; onboard a fresh install with: bash scripts/onboard.sh"

# Supported operating systems: macOS (nix-darwin) and NixOS. Other Linux
# distributions, including Raspberry Pi OS, have no target in this phase.
case "$(uname -s)" in
  Darwin) os=darwin ;;
  Linux)
    grep -qx 'ID=nixos' "${SWITCH_OS_RELEASE:-/etc/os-release}" 2>/dev/null \
      || die "this Linux host is not NixOS (Raspberry Pi OS is unsupported); nothing to activate"
    os=nixos
    ;;
  *) die "unsupported operating system: $(uname -s)" ;;
esac
case "$(uname -m)" in
  arm64 | aarch64) arch=aarch64 ;;
  x86_64) arch=x86_64 ;;
  *) die "unsupported architecture: $(uname -m)" ;;
esac
if [ "$os" = darwin ]; then system="$arch-darwin"; else system="$arch-linux"; fi

uid="$(id -u)"
login="$(id -un)"
[ "$uid" != 0 ] || die "run as the normal login user; nh elevates itself"

# Pull first so a switch activates what's pushed, not a stale checkout.
# --ff-only never merges; offline or diverged warns and switches what's local.
# Over HTTPS (the repo is public), so pulling needs no GitHub key: machines
# that aren't workstations have none.
flake=$root
if [ -n "$revision" ]; then
  # Pin Nix itself, even if a nightly upgrade moves HEAD during the build.
  flake="$root?rev=$revision"
else
  git -C "$root" -c url.https://github.com/.insteadOf=git@github.com: pull --ff-only --quiet \
    || printf 'switch: git pull failed; switching the local checkout as-is\n' >&2
fi

# flake.nix is generated from the modules' flake-file.inputs; a stale one
# would silently build with the old inputs.
nix build --no-link --no-update-lock-file --no-write-lock-file "$flake#checks.$system.check-flake-file" \
  || die "the flake.nix check failed (see above). If it shows a diff, flake.nix is out of date with the modules' flake-file.inputs: run 'just write-flake', then switch"

# Each secret is encrypted for exactly the hosts that declare it; a host
# missing from one would fail partway through activation.
nix build --no-link --no-update-lock-file --no-write-lock-file "$flake#checks.$system.secrets" \
  || die "the secrets check failed (see above). If it names a secret, its readers aren't the hosts that declare it: run 'just secrets-rekey', then switch"

if [ $# -eq 1 ]; then
  target="$1"
  selection="explicit target"
else
  target="$(hostname)"
  selection="local hostname"
fi
[[ "$target" =~ ^[a-z0-9]+(-[a-z0-9]+)*$ ]] \
  || die "'$target' is not a valid target name; run 'just switch <target>' with a registered target"

nix_eval() {
  nix eval --raw --no-update-lock-file "$@"
}

registered="$(nix_eval "$flake#hosts" --apply 'hosts: builtins.concatStringsSep " " (builtins.attrNames hosts)')"
case " $registered " in
  *" $target "*) ;;
  *) die "'$target' is not a registered target (registered: $registered); this machine's hostname must match one, or pass it explicitly to bootstrap" ;;
esac

# One evaluation, one fact per line. Command substitution (not process
# substitution) so a failing nix eval aborts under set -e.
# shellcheck disable=SC2016
facts="$(nix_eval "$flake#hosts.$target" \
  --apply 'host: "${host.system}\n${host.login}\n${toString host.uid}\n${host.dotfiles}"')"
{
  IFS= read -r want_system
  IFS= read -r want_login
  IFS= read -r want_uid
  IFS= read -r want_dotfiles
} <<EOF
$facts
EOF
[ -n "$want_dotfiles" ] || die "incomplete inventory facts for $target: $facts"

[ "$system" = "$want_system" ] || die "target $target is $want_system but this machine is $system"
[ "$login" = "$want_login" ] || die "target $target expects login '$want_login' but you are '$login'"
[ "$uid" = "$want_uid" ] || die "target $target expects uid $want_uid but you are $uid"
[ "$root" = "$want_dotfiles" ] || die "checkout $root is not the target's dotfiles path $want_dotfiles"

printf '%s: %s -> %s (%s) as %s from %s\n' "$action" "$selection" "$target" "$system" "$login" "$root"

if [ -n "$revision" ]; then
  changes=$(git -C "$root" status --porcelain --untracked-files=normal)
  [ -z "$changes" ] && [ "$(git -C "$root" rev-parse HEAD)" = "$revision" ] \
    || die "checkout changed; refusing to activate anything other than clean $revision"
fi

# Both phases use the same installable so Nix can reuse the build at switch time.
case "$os" in
  darwin) kind=darwin ;;
  nixos) kind=os ;;
esac
exec nh "$kind" "$action" --hostname "$target" --no-update-lock-file --no-write-lock-file "$flake"
