# justfile for dotfiles management
# Run `just` or `just --list` to see all available commands

# Default recipe - list all available commands
default:
    @just --list

# Pull, rebuild and switch this host's registered configuration; TARGET only for one-time bootstrap
switch TARGET='':
    {{ quote(justfile_directory() / "scripts/utils/switch.sh") }} {{ if TARGET == '' { '' } else { quote(TARGET) } }}

# Switch this workstation and reachable fleet machines to the same pushed main revision
switch-all:
    {{ quote(justfile_directory() / "scripts/utils/switch-all.sh") }}

# Check that this machine's declared setup is in effect (read-only)
doctor:
    {{ quote(justfile_directory() / "scripts/utils/doctor.sh") }}

# Regenerate flake.nix from the inputs modules declare (flake-file.inputs), then lock added/removed ones
write-flake:
    nix run .#write-flake
    nix flake lock

# Regenerate flake.nix, then update all inputs (or just the named ones)
update *INPUTS: write-flake
    nix flake update {{INPUTS}}

# Clean up old generations and garbage collect
clean:
    #!/usr/bin/env bash
    set -euo pipefail
    case "$(uname -s)" in Darwin) kind=darwin ;; *) kind=nixos ;; esac
    # Retention is this host's programs.nh.clean.extraArgs, set by the nix-gc feature.
    args=$(nix eval --raw {{ quote(justfile_directory()) }}"#${kind}Configurations.$(hostname).config.programs.nh.clean.extraArgs")
    nh clean all $args --optimise

# Reading a secret needs the admin key, which sops fetches from 1Password
# when it needs one; nothing is written to disk. Setting one doesn't:
# encrypting only uses the readers' public keys.
export SOPS_AGE_KEY_CMD := "op document get sops-admin"

# The 1Password app unlocks op on desktops; elsewhere sign in for this recipe.
op_signin := 'op whoami >/dev/null 2>&1 || eval "$(op signin)"'

# .sops.yaml lists each secret's readers: the hosts that declare it.
sops_config := 'install -m 0644 "$(nix build --no-link --print-out-paths .#sops-config)" .sops.yaml'

# Fails, naming the secret, when a file's readers aren't the hosts that declare it.
check_secrets := 'nix build --no-link ".#checks.$(nix eval --raw --impure --expr builtins.currentSystem).secrets"'

# Set or rotate one secret, from a hidden prompt or stdin (declare sops.secrets.<name> in a feature first)
secret-set NAME:
    #!/usr/bin/env bash
    set -euo pipefail
    name={{ quote(NAME) }}
    file="secrets/$name.yaml"
    [[ $name =~ ^[a-z0-9_-]+$ ]] || { echo "secret names use a-z, 0-9, _ and -" >&2; exit 1; }
    # sops would store a key with this suffix in plaintext.
    [[ $name != *_unencrypted ]] || { echo "secret names can't end in _unencrypted" >&2; exit 1; }
    {{ sops_config }}
    grep -qxF "  - path_regex: ^secrets/$name\\.yaml\$" .sops.yaml \
      || { echo "no host declares sops.secrets.$name; declare it in a feature (and git add it) first" >&2; exit 1; }
    if [ -t 0 ]; then
      read -rsp "Value for $name: " value; echo
      # read without readline keeps a terminal's bracketed-paste markers.
      value=${value#$'\e[200~'}; value=${value%$'\e[201~'}
    else
      value=$(cat)
      # A file's worth of lines (a dotenv) ends in a newline; a token doesn't.
      [[ $value != *$'\n'* ]] || value+=$'\n'
    fi
    [ -n "$value" ] || { echo "empty value; $file left as it was" >&2; exit 1; }
    # The value goes through stdin, so it's in no argv or shell history.
    encrypted=$(printf '%s' "$value" | jq -Rs --arg name "$name" --arg date "$(date +%F)" '{($name): ., rotated_unencrypted: $date}' \
      | sops encrypt --filename-override "$file" --input-type json --output-type yaml /dev/stdin)
    mkdir -p secrets
    printf '%s\n' "$encrypted" > "$file"
    # Git-backed flakes don't see untracked files.
    git add -- "$file" .sops.yaml
    echo "Set $name. Commit and push, then switch the hosts that use it (just secrets-status)."

# Edit one secret in $EDITOR (sops keeps a plaintext temp copy while it is open)
secrets-edit NAME:
    #!/usr/bin/env bash
    set -euo pipefail
    file=secrets/{{ quote(NAME) }}.yaml
    {{ op_signin }}
    before=$(cksum < "$file")
    sops edit "$file"
    [ "$before" = "$(cksum < "$file")" ] || sops set "$file" '["rotated_unencrypted"]' "\"$(date +%F)\""

# List each secret, when it was last set and the hosts that read it (all, or only HOST's)
secrets-status HOST='':
    #!/usr/bin/env bash
    set -euo pipefail
    nix eval --json .#secrets \
      | jq -r --arg host {{ quote(HOST) }} 'to_entries[] | select($host == "" or (.value | index($host))) | "\(.key)\t\(.value | join(" "))"' \
      | while IFS=$'\t' read -r name hosts; do
          date=$(sed -n 's/^rotated_unencrypted: "\{0,1\}\([^"]*\)"\{0,1\}$/\1/p' "secrets/$name.yaml" 2>/dev/null || true)
          printf '%s\t%s\t%s\n' "${date:-missing}" "$name" "$hosts"
        done | sort | column -t -s $'\t'

# Re-encrypt each secret for the hosts that declare it now (after adding or removing a host, a host key or a feature)
secrets-rekey:
    #!/usr/bin/env bash
    set -euo pipefail
    {{ op_signin }}
    {{ sops_config }}
    shopt -s nullglob
    for file in secrets/*.yaml; do
      name=$(basename "$file" .yaml)
      grep -qxF "  - path_regex: ^secrets/$name\\.yaml\$" .sops.yaml \
        || { echo "$file is declared by no host; git rm it, then rerun" >&2; exit 1; }
      before=$(cksum < "$file")
      sops updatekeys --yes "$file"
      # A new data key where the readers changed, so a removed machine can't
      # read later versions; set the secret again if it may have seen it.
      [ "$before" = "$(cksum < "$file")" ] || sops rotate --in-place "$file"
    done
    {{ check_secrets }}
    echo "Rekeyed. Commit and push .sops.yaml and secrets/."

# Replace this workstation's login key: new ~/.ssh/id_ed25519, declared as its sshKey and swapped on GitHub
ssh-rotate:
    #!/usr/bin/env bash
    set -euo pipefail
    host=$(hostname); host=${host%%.*}
    nix eval --json ".#hosts.$host.features" | jq -e 'index("workstation")' >/dev/null \
      || { echo "$host isn't a workstation, so it has no login key" >&2; exit 1; }
    file=modules/hosts/$host/default.nix
    [ -f "$file" ] || file=modules/hosts/$host.nix
    key=$HOME/.ssh/id_ed25519
    old=$(cut -d' ' -f1,2 "$key.pub" 2>/dev/null || true)
    mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
    rm -f "$key.new" "$key.new.pub"
    ssh-keygen -q -t ed25519 -N "" -C "$(id -un)@$host" -f "$key.new"
    new=$(cut -d' ' -f1,2 "$key.new.pub")
    # GitHub and the host file first: a failure up to here leaves the old key in use.
    gh ssh-key add "$key.new.pub" --title "$host" \
      || { echo "GitHub refused the key; if gh lacks the scope: gh auth refresh -h github.com -s admin:public_key" >&2; exit 1; }
    line="    sshKey = \"$new\";"
    awk -v add="$line" -v after="    login = \"$(id -un)\";" '
      /^[[:space:]]*sshKey[[:space:]]*=/ { if (!done) print add; done = 1; next }
      { print }
      $0 == after && !done { print add; done = 1 }' "$file" > "$file.tmp"
    grep -qxF "$line" "$file.tmp" || { rm "$file.tmp"; echo "no login line in $file to put sshKey after; add this by hand: $line" >&2; exit 1; }
    mv "$file.tmp" "$file"
    mv -f "$key.new" "$key" && mv -f "$key.new.pub" "$key.pub"
    if [ -n "$old" ]; then
      for id in $(gh api user/keys --jq ".[] | select(.key == \"$old\") | .id"); do gh ssh-key delete "$id" --yes; done
    fi
    echo "Rotated. Commit and push $file; the other machines accept the new key after their next switch."

# Format all nix files
fmt:
    nix fmt

# Search for a package
search PACKAGE:
    nix search nixpkgs {{PACKAGE}}

# Show package information
show PACKAGE:
    nix-env -qa --description {{PACKAGE}}
