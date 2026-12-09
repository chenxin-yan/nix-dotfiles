#!/usr/bin/env bash
# Read-only check that what Nix declares for this machine is in effect:
# its host key, published secrets, the SSH agent and GitHub access. Run after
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
  builtins.concatStringsSep "\n" (map (s: "${if s.owner == null then "root" else s.owner} ${s.path}") (builtins.attrValues (cfg.sops.secrets or { })))' 2>/dev/null)" \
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

agent="$(ssh -G github.com 2>/dev/null | awk '$1 == "identityagent" { $1 = ""; sub(/^ /, ""); print }')"
case "$agent" in
  "" | none | SSH_AUTH_SOCK) ;;
  *)
    if [ ! -S "$agent" ]; then
      bad "no SSH agent socket at $agent; turn it on in 1Password → Settings → Developer"
    elif SSH_AUTH_SOCK="$agent" ssh-add -l >/dev/null 2>&1; then
      ok "1Password's SSH agent offers a key"
    else
      bad "1Password's SSH agent offers no keys; unlock 1Password and check ~/.config/1Password/ssh/agent.toml"
    fi
    ;;
esac

# Only machines I work from push to GitHub; the others pull over HTTPS and
# have no key there.
if nix eval --json --no-update-lock-file "$root#hosts.$target.features" 2>/dev/null \
  | jq -e 'index("workstation")' >/dev/null; then
  github="$(ssh -T -o BatchMode=yes -o ConnectTimeout=10 git@github.com 2>&1)"
  case "$github" in
    *"successfully authenticated"*) ok "GitHub accepts this machine's SSH key" ;;
    *)
      if [ -f "$HOME/.ssh/id_ed25519.pub" ]; then
        bad "GitHub rejects SSH: ${github%%$'\n'*}; add this machine's key: gh auth login -p ssh, or gh ssh-key add ~/.ssh/id_ed25519.pub --title $target"
      else
        bad "GitHub rejects SSH: ${github%%$'\n'*}"
      fi
      ;;
  esac
fi

exit "$failed"
