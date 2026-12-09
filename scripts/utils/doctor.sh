#!/usr/bin/env bash
# Read-only check that what Nix declares for this machine is in effect:
# its host key, published secrets, its login key and GitHub access. Run after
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

# Only machines I work from have a login key, for the other machines and
# GitHub; the rest pull over HTTPS. From the private half, which is what
# logs in.
if nix eval --json --no-update-lock-file "$root#hosts.$target.features" 2>/dev/null \
  | jq -e 'index("workstation")' >/dev/null; then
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
