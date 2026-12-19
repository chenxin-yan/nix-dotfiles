# Fleet operations

Run from `~/dotfiles`. See [setup](../README.md#setup) for new machines.

## App sign-ins

- **1Password CLI** (for `just secrets-rekey` and `just secrets-edit`): sign in and enable _Settings → Developer → Integrate with 1Password CLI_ (Mac: `open onepassword://settings/developers`). On headless hosts, use `op account add`.
- **Desktop:** enable Obsidian Sync and, on Macs, Raycast sync and the Homerow license. Servers sync Obsidian headlessly via SOPS.
- **Pi coding agent:** run `/login openai-codex`. Anthropic uses `claude-oauth-token` from SOPS; run `/logout anthropic` if `auth.json` overrides it.
- **Gemini in Pi:** get `roles/aiplatform.user` on the work GCP project. Run `gcloud auth application-default login --project=<project>` (add `--no-launch-browser` over SSH), then `/login google-vertex` → _Application Default Credentials_ → project → `global`. Until then, Ctrl+P skips Neon.

## SSH and SOPS

SSH accepts only the personal and workstation login keys. No root or password logins. Hosts ignore `~/.ssh/authorized_keys`.

| Key | Where it lives | What it does |
| --- | --- | --- |
| Personal | 1Password; [`personalKey`](../modules/features/system/sshd.nix) | Emergency and phone SSH access |
| Workstation login | `~/.ssh/id_ed25519`, no passphrase; `sshKey` | Fleet SSH and GitHub pushes |
| Host | `/etc/ssh/ssh_host_ed25519_key`, root only; `hostKey` | Pinned in `known_hosts`; decrypts this host's secrets |
| SOPS admin | 1Password document `sops-admin`; [`admin`](../modules/flake/sops.nix) | Decrypts all secrets and changes readers |

Only workstations declare `sshKey`. It permits pushes to `main` (deployed nightly), not SOPS admin access.

### Set or rotate a secret

Nix generates `.sops.yaml` from `sops.secrets.<name>` declarations. `just switch` and `just doctor` check that each `secrets/<name>.yaml` is encrypted for the admin and exactly those hosts.

1. Include the `secrets` feature. For a user-owned secret, declare `sops.secrets.<name>.owner = host.login;`. Read `osConfig.sops.secrets.<name>.path` at runtime, never during evaluation.
2. Use `just secret-set <name>` (hidden prompt or stdin, no 1Password) or `just secrets-edit <name>` (`$EDITOR`, requires 1Password).
3. Commit, push and `just switch` the hosts listed by `just secrets-status`.

### Change secret readers

Edit the features or `hostKey`, then run `just secrets-rekey` with [1Password](#app-sign-ins). Commit and push the host changes, `.sops.yaml` and encrypted secrets together.

### Rotate SSH keys

- **Login:** run `just ssh-rotate` on the workstation. Commit and push the new public key, then `just switch` the other hosts. The recipe updates GitHub; update other services manually.
- **Personal:** generate the key in 1Password, replace `personalKey`, add it to GitHub and switch all hosts before deleting the old key.

## Recovery

### Lost or compromised host

1. Record the affected secrets with `just secrets-status <host>` **before** removing the host.
2. Remove the host config and [rekey](#change-secret-readers). Run `just switch` on the remaining hosts.
3. Remove the machine from Tailscale. For a workstation, revoke its GitHub key with `gh ssh-key list` and `gh ssh-key delete <id>`.
4. Rotate the affected credentials with their providers. Old ciphertext remains in Git history.

### Lost admin key

Create a new 1Password document and set [`admin`](../modules/flake/sops.nix) to the printed public key:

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

Reset secrets with no surviving reader. If the admin key was stolen, also run `sops rotate --in-place` on every secret file. Collect the updated files and verify with `just doctor`.

## Outside Nix

Check these periodically:

- **Macs:** System Settings → Software Update; `brew update && brew upgrade` for Homebrew.
- **Workstations:** `pi update --extensions` for unpinned npm extensions.
- **Claude token (annual):** `NIXPKGS_ALLOW_UNFREE=1 nix run --impure --inputs-from . nixpkgs#claude-code -- setup-token`, then `just secret-set claude-oauth-token`.
- **Framework:** have the LUKS passphrase from 1Password ready. Run `fwupdmgr refresh && fwupdmgr update`. The next boot asks for the passphrase and reseals the TPM. Hold Space at power-on for the boot menu or BIOS.
- **Mini PC (GEEKOM A6):** download the BIOS from GEEKOM support and flash manually.
- **Raspberry Pi:** `nix shell --inputs-from . nixpkgs#raspberrypi-eeprom -c sudo rpi-eeprom-update -a`, then reboot.
