#!/usr/bin/env bash
# Read-only check that what Nix declares for this machine is in effect:
# host identity, secrets, workstation tools and charge limits. Run after
# onboarding or a switch:
#   just doctor
# Keep this runnable by macOS /bin/bash 3.2: no mapfile, arrays or ${var,,}.

set -uo pipefail

root="$(cd -P "$(dirname "$0")/../.." && pwd -P)"
failed=0
ok() { printf '  ✓ %s\n' "$1"; }
bad() { printf '  ✗ %s\n' "$1"; failed=1; }

case "$(uname -s)" in
  Darwin) kind=darwinConfigurations ;;
  *) kind=nixosConfigurations ;;
esac
target="$(hostname)"
target="${target%%.*}"

registered="$(nix eval --raw --no-update-lock-file "$root#hosts" \
  --apply 'hosts: builtins.concatStringsSep " " (builtins.attrNames hosts)' 2>/dev/null)"
case " $registered " in
  *" $target "*) ok "$target is a registered target" ;;
  *)
    bad "$target is not a registered target (registered: $registered)"
    exit 1
    ;;
esac

hostkey=/etc/ssh/ssh_host_ed25519_key.pub
declared="$(nix eval --raw --no-update-lock-file "$root#hosts.$target.hostKey" 2>/dev/null)"
if [ ! -r "$hostkey" ]; then
  bad "no $hostkey; rerun bash scripts/onboard.sh"
elif [ "$(cut -d' ' -f1,2 "$hostkey")" = "$declared" ]; then
  ok "host key is the declared one"
else
  bad "host key is not hosts.$target.hostKey; set it to '$(cut -d' ' -f1,2 "$hostkey")' in modules/hosts/, then just secrets-rekey"
fi

if nix build --no-link --no-update-lock-file \
  "$root#checks.$(nix eval --raw --impure --expr builtins.currentSystem).secrets" 2>/dev/null; then
  ok "every secret is encrypted for exactly the hosts that declare it"
else
  bad "secrets don't match the hosts' declarations; just secrets-rekey"
fi

# A secret owned by the login must be readable here. Others (system services'
# secrets; sops-nix makes an unset owner root) are only checked to exist,
# without sudo.
secrets="$(nix eval --raw --no-update-lock-file "$root#$kind.$target.config" --apply 'cfg:
  builtins.concatStringsSep "\n" (map (s: (if s.owner == null then "root" else s.owner) + " " + s.path) (builtins.attrValues (cfg.sops.secrets or { })))' 2>/dev/null)" \
  || bad "could not evaluate $target's secrets; run nix flake check to see why"
while read -r owner path; do
  [ -n "$path" ] || continue
  if [ "$owner" = "$(id -un)" ]; then
    if [ -r "$path" ]; then
      ok "secret $path is readable"
    else
      bad "secret $path is not readable; check sops-install-secrets in the last switch"
    fi
  elif [ -e "$path" ]; then
    ok "secret $path exists (owned by $owner)"
  else
    bad "secret $path is missing; check sops-install-secrets in the last switch"
  fi
done <<EOF
$secrets
EOF

features="$(nix eval --json --no-update-lock-file "$root#hosts.$target.features")" \
  || bad "could not evaluate $target's features"
has_feature() { jq -e --arg name "$1" 'index($name)' <<<"$features" >/dev/null; }

if has_feature nvim; then
  lock="$root/modules/features/cli/nvim/config/lazy-lock.json"
  plugins="${XDG_DATA_HOME:-$HOME/.local/share}/nvim/lazy"
  if ! pins="$(jq -er 'to_entries[] | [.key, .value.commit] | @tsv' "$lock")"; then
    bad "could not read plugin revisions from $lock"
  else
    drift=0
    while read -r name revision; do
      if [ "$(git -C "$plugins/$name" rev-parse --verify HEAD 2>/dev/null)" != "$revision" ]; then
        printf '    %s: missing or not at %s\n' "$name" "$revision"
        drift=$((drift + 1))
      fi
    done <<EOF
$pins
EOF
    if [ "$drift" -eq 0 ]; then
      ok "Neovim plugins match lazy-lock.json"
    else
      bad "$drift Neovim plugins differ; check local edits before :Lazy restore"
    fi
  fi
fi

# Compare UPower with udev's configured cap, not the battery percentage.
# A full-charge override is intentional, including across reboots.
if command -v upower >/dev/null; then
  for limit in /sys/class/power_supply/BAT*/charge_control_end_threshold; do
    [ -r "$limit" ] || continue
    device=${limit%/*}
    battery=${device##*/}
    if ! cap=$(udevadm info --query=property --property=CHARGE_LIMIT --value "$device"); then
      bad "cannot read $battery charge settings from udev"
      continue
    fi
    cap=${cap##*,}
    case "$cap" in ''|_) continue ;; esac
    if ! state=$(busctl --json=short get-property org.freedesktop.UPower \
      "/org/freedesktop/UPower/devices/battery_$battery" org.freedesktop.UPower.Device \
      ChargeThresholdEnabled ChargeEndThreshold | jq -ser 'map(.data) | @tsv'); then
      bad "cannot read $battery charge settings from UPower"
    else
      read -r enabled configured <<<"$state"
      if [ "$configured" != "$cap" ]; then
        bad "$battery: UPower reports $configured%, udev specifies $cap%; check after reboot"
      elif [ "$enabled" = false ]; then
        ok "$battery: $cap% cap switched off"
      elif [ "$(<"$limit")" = "$cap" ]; then
        ok "$battery: $cap% charge cap active"
      else
        bad "$battery: UPower enabled $cap%, but $limit differs"
      fi
    fi
  done
fi

# Only machines I work from have a login key, for the other machines and
# GitHub; the rest pull over HTTPS. From the private half, which is what
# logs in.
if has_feature workstation; then
  sshkey="$HOME/.ssh/id_ed25519"
  declared_login="$(nix eval --raw --no-update-lock-file "$root#hosts.$target.sshKey" 2>/dev/null)"
  if [ "$(ssh-keygen -y -P "" -f "$sshkey" 2>/dev/null | cut -d' ' -f1,2)" = "$declared_login" ]; then
    ok "login key is the declared one"
  else
    bad "$sshkey is not hosts.$target.sshKey (or has a passphrase); just ssh-rotate"
  fi
  # IdentitiesOnly and no agent: this key alone, not one an SSH session forwarded.
  github="$(ssh -T -o BatchMode=yes -o ConnectTimeout=10 -o IdentitiesOnly=yes -o IdentityAgent=none \
    -i "$sshkey" git@github.com 2>&1)"
  case "$github" in
    *"successfully authenticated"*) ok "GitHub accepts this machine's login key" ;;
    *) bad "GitHub rejects this machine's login key: ${github%%$'\n'*}; just ssh-rotate" ;;
  esac
fi

exit "$failed"
