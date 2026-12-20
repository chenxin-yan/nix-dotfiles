# After onboarding

Use this checklist after [installation](installation.md) or the onboarding wizard. Nix installs the tools. You still need to authorize devices, sign in to personal accounts and grant OS permissions. Skip anything you already completed in the wizard.

Start with [every host](#every-host), follow the row for your machine, then [verify and publish](#verify-and-publish).

| Machine | Additional checks |
| --- | --- |
| `macbook`, `work-macbook` | [Workstation](#workstations), [desktop](#desktops), [macOS permissions](#macos-permissions) |
| `framework` | [Boot and resume](#framework), [workstation](#workstations), [desktop](#desktops) |
| `minipc` | [Workstation](#workstations) and [server](#servers) |
| `pi` (Raspberry Pi) | [Server](#servers) only. No workstation login key or GitHub sign-in. |

## Every host

- [ ] Open a new login shell, run `cd ~/dotfiles` and check `hostname -s`. It should match [the host inventory](../modules/hosts/). Verify `just --list` works.
- [ ] Run `tailscale status`. If signed out, run `sudo tailscale up` and open the sign-in URL on a trusted device. Check that the online device owns the exact inventory name in [MagicDNS](maintenance.md#tailscale-machine-names), not a suffixed name like `minipc-1`. Rebuilds and reboots normally preserve sign-in; [key expiry](maintenance.md#access-and-credentials) can require another login.

### 1Password CLI

Only required for admin tasks such as `just secrets-rekey` and `just secrets-edit`. Hosts decrypt their own secrets with their SSH host key.

- [ ] **Desktop:** sign in and enable _Settings → Developer → Integrate with 1Password CLI_. On a Mac, `open onepassword://settings/developers` opens the settings.
- [ ] **Headless:** if this is a trusted admin workstation, run `op account add` once, then `eval "$(op signin)"` when you need a session.
- [ ] Check `op whoami` shows the intended account. Don't copy the SOPS admin key onto the machine.

## Workstations

- [ ] **GitHub:** check `gh auth status`. If needed, run `gh auth login -h github.com -p ssh` and accept the upload of `~/.ssh/id_ed25519.pub`. If already signed in but the key is missing on GitHub, run `gh ssh-key add ~/.ssh/id_ed25519.pub --title "$(hostname -s)"`. Use the wizard's key, not a new one.

### Pi coding agent

These are accounts for the `pi` CLI, not the Raspberry Pi. Set up the providers you use.

- [ ] **OpenAI:** in `pi`, run `/login openai-codex` and complete the browser flow.
- [ ] **Anthropic:** the [wrapper](../modules/features/agents/pi/default.nix) reads `claude-oauth-token` from SOPS. If a saved login overrides it, run `/logout anthropic` once.
- [ ] **Gemini:** get `roles/aiplatform.user` on the work GCP project. Run `gcloud auth application-default login --project=<project>` (add `--no-launch-browser` over SSH). In `pi`, choose `/login google-vertex` → _Application Default Credentials_ → project → `global`.
- [ ] Check that the configured models are available. Until Vertex is set up, Ctrl+P skips Neon.

## Desktops

- [ ] Sign in to Obsidian Sync and link the intended vault. Confirm recent notes appear before editing.
- [ ] On Macs, enable Raycast sync and activate the Homerow license. Check that your settings and shortcuts work.

### macOS permissions

- [ ] **Kanata won't prompt** because it runs as root. Allow the Karabiner driver in _System Settings → General → Login Items & Extensions_.
- [ ] Under _Privacy & Security_, open **Input Monitoring** and **Accessibility** in turn. Click **+**, press ⌘⇧G and enter `/usr/local/libexec/nix-kanata/kanata`. Enable it in both lists. Never grant access to a `/nix/store` path.
- [ ] Test a remapped key on the built-in keyboard. If it fails, check `~/Library/Logs/kanata.error.log`. The grants survive rebuilds unless `/var/db/nix-kanata` is lost.
- [ ] Approve Accessibility or Input Monitoring prompts for OmniWM (AeroSpace on `macbook`), Espanso, Homerow, OpenLogi and Raycast. Allow SketchyBar and other expected background items in _Login Items & Extensions_.
- [ ] Log out and back in if the Spaces setting or Spotlight shortcut hasn't changed. Check window switching and the Raycast hotkey.

## Framework

Complete [first boot](installation.md#framework-first-boot) before these checks. Keep the LUKS recovery passphrase available.

- [ ] `bootctl status` shows `Secure Boot: enabled (user)`. After TPM enrollment, confirm a normal boot unlocks the disk automatically.
- [ ] `findmnt -no SOURCE /` reports `/dev/mapper/cryptroot`. `swapon --show` lists `/var/lib/swapfile` (64 GiB).
- [ ] Compare `/sys/power/resume` with `lsblk -dnro MAJ:MIN /dev/mapper/cryptroot`. Compare `/sys/power/resume_offset` with the first physical page from `sudo filefrag -v -b4096 /var/lib/swapfile`. **Don't hibernate if either differs.** [Update the offset](installation.md#framework-first-boot) if the file was recreated.
- [ ] Save your work. At the laptop, run `systemctl hibernate`, power back on and confirm the same session returns.
- [ ] Optional: enroll a fingerprint with `fprintd-enroll` and test with `fprintd-verify`. The login screen still uses your password to unlock the keyring.

## Servers

- [ ] Check `systemctl --user is-active atlas-sync.service`. The [headless Obsidian service](../modules/features/services/obsidian-headless.nix) uses SOPS, not a desktop sign-in.
- [ ] Check `systemctl list-timers nixos-upgrade.timer` for the next [nightly rebuild](maintenance.md#nix-updates).

## Verify and publish

- [ ] In `~/dotfiles`, run `just doctor`. It checks registration, host identity, secret recipients and local secret files. On workstations it also verifies the login key and GitHub SSH access. It doesn't test Tailscale, app sessions or firmware.
- [ ] Review `git status`, `git diff` and `git diff --cached` even if the wizard made no changes. Commit and push the verified host changes (including Framework’s `resume_offset`) with any changes to `.sops.yaml` and encrypted secrets. Never commit private keys. If you replaced a workstation key, revoke the old key on GitHub after verifying the new one.
- [ ] Run `just switch` on the other machines so they trust the new keys. From a workstation, run `ssh <host> hostname -s` and check the returned name. If the host key changed unexpectedly, stop and check the [registered key](secrets.md#ssh-and-sops).
