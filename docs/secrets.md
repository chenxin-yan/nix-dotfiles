# Secrets and keys

Run these commands from `~/dotfiles`. Keep private keys and plaintext secrets out of Git and the Nix store.

## SSH and SOPS

Normal SSH accepts only the personal and workstation login keys. No root or password logins. Hosts ignore `~/.ssh/authorized_keys`. The separate [minipc initrd SSH service](maintenance.md#unlock-minipc-over-ethernet) accepts only the designated workstation key and only runs the disk unlock prompt.

| Key | Where it lives | What it does |
| --- | --- | --- |
| Personal | 1Password; [`personalKey`](../modules/features/system/sshd.nix) | Emergency and phone SSH access |
| Workstation login | `~/.ssh/id_ed25519`, no passphrase; `sshKey` | Fleet SSH and GitHub pushes |
| Host | `/etc/ssh/ssh_host_ed25519_key`, root only; `hostKey` | Pinned in `known_hosts`; decrypts this host's secrets |
| SOPS admin | 1Password document `sops-admin`; [`admin`](../modules/flake/sops.nix) | Decrypts all secrets and changes readers |

Only workstations declare `sshKey`. Treat access to a workstation’s login key as access to the fleet: it allows GitHub pushes, and servers with automatic upgrades deploy `main` nightly.

| Capability | SOPS admin key | Host key | Workstation login key |
| --- | --- | --- | --- |
| Decrypt secrets | All | Only this host’s | No |
| Rekey the entire fleet | Yes | No | No |
| SSH to other hosts or push to GitHub | No | No | Yes |

A workstation has both a host key and a login key. A server without the `workstation` role has only a host key and pulls over HTTPS.

### Set or rotate a secret

Nix [generates `.sops.yaml`](../modules/flake/sops.nix) from `sops.secrets.<name>` declarations. `just switch` and `just doctor` check that each `secrets/<name>.yaml` is encrypted for the admin and exactly those hosts.

1. For a new secret, include the `secrets` feature. For a user-owned secret, declare `sops.secrets.<name>.owner = host.login;`. Stage new modules so the flake sees them. Use `osConfig.sops.secrets.<name>.path` to read the value at runtime, never during Nix evaluation.
2. Create or replace the value with `just secret-set <name>` (hidden prompt or stdin, no 1Password). Only use `just secrets-edit <name>` for an **existing** file (`$EDITOR`, requires 1Password).
3. Commit, push and `just switch` the hosts listed by `just secrets-status`.

### Change secret readers

1. Edit the feature selection or set `hostKey` in [the host config](../modules/hosts/) to the public SSH host key (type and key, no comment).
2. Run `just secrets-rekey` with [1Password](post-install.md#1password-cli). It updates recipients and rotates the SOPS data key for files whose readers changed.
3. Commit and push the host changes, `.sops.yaml` and encrypted secrets together. Run `just switch` on the affected hosts. If preparing a fresh install, refresh the installer checkout before continuing.

Rekeying changes who can decrypt the current files. It does **not** revoke credentials a previous reader already saw.

### Rotate SSH keys

- **Login:** run `just ssh-rotate` on the workstation. Commit and push the new public key, then `just switch` the other hosts. The recipe updates GitHub; update other services manually.
- **Personal:** generate the key in 1Password, replace `personalKey`, add it to GitHub and switch all hosts before deleting the old key.

## Recovery

### Lost or compromised host

1. Record the affected secrets with `just secrets-status <host>` **before** removing the host.
2. **Before removing `macbook`**, update [minipc’s imports](../modules/hosts/minipc/default.nix) so the configuration still evaluates:
   - With a trusted replacement workstation, change `config.hosts.macbook.sshKey` to its `sshKey`. On the trusted, unlocked `minipc`, run `sudo ssh-keygen -y -f /etc/secrets/initrd/minipc-ssh-ed25519 | cut -d' ' -f1,2`. Transfer only the public output over a trusted channel. Save `minipc-unlock <output>` as one line in `~/.ssh/minipc-unlock.known_hosts` on the replacement for [LAN unlock](maintenance.md#unlock-minipc-over-ethernet).
   - Without a replacement, arrange console access and remove the `_lan-unlock.nix` import instead.
3. Remove the host config and [rekey](#change-secret-readers). Switch all remaining hosts to remove the old SSH key. For `minipc`, verify the replacement unlock path before relying on it. Older boot entries can still contain the previous authorized key.
4. Remove the machine from Tailscale. For a workstation, revoke its GitHub key with `gh ssh-key list` and `gh ssh-key delete <id>`.
5. Rotate the affected credentials with their providers. Old ciphertext remains in Git history.

### Lost admin key

On a trusted workstation, make sure no other 1Password item is named `sops-admin`. Create the new document and set [`admin`](../modules/flake/sops.nix) to the printed public key:

```sh
nix shell nixpkgs#age -c sh -c 'age-keygen 2>/dev/null | op document create - --title sops-admin --file-name keys.txt >/dev/null && op document get sops-admin | age-keygen -y'
```

With the updated config on each surviving host, re-encrypt the secrets it can read:

```sh
install -m 0644 "$(nix build --no-link --print-out-paths .#sops-config)" .sops.yaml
key="$(sudo "$(command -v ssh-to-age)" -private-key -i /etc/ssh/ssh_host_ed25519_key)"
for name in $(just secrets-status "$(hostname -s)" | awk '{ print $2 }'); do SOPS_AGE_KEY="$key" sops updatekeys --yes "secrets/$name.yaml"; done
unset key
```

Collect the updated files on the trusted workstation. Reset secrets with no surviving reader. If the old key was stolen, sign in to 1Password and rotate each file’s data key **with the new admin key**:

```sh
for file in secrets/*.yaml; do
  SOPS_AGE_KEY_CMD='op document get sops-admin' sops rotate --in-place "$file" || exit 1
done
```

Rotate exposed credentials with their providers too: old ciphertext remains in Git history. Check `just doctor`, then commit and push the updated config and encrypted files together.
