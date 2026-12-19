# dotfiles

One Nix flake for NixOS and Apple Silicon Macs, with Home Manager and nix-darwin.

## Setup

| Machine | Start here |
| --- | --- |
| Apple Silicon Mac | Install Xcode tools (`xcode-select --install`), then [onboard](#onboard). |
| Blank drive for `minipc` or `framework` | [Install with Disko](docs/disko.md). **This erases the drive.** Set the password before rebooting. |
| Raspberry Pi 5 | [Flash the Pi image](#raspberry-pi-5). Skip the wizard. |
| Other NixOS machines | Install NixOS if needed, then [onboard](#onboard) with a unique host name. |

### Onboard

Use your normal account with [Nix](https://nixos.org/download/) and Git. On NixOS without Git, start `nix-shell -p git` first. No `just` required.

**Mac:** let nix-homebrew manage Homebrew. Activation removes undeclared packages and may delete cask data.

```sh
git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles &&
  cd ~/dotfiles &&
  bash scripts/onboard.sh
```

The wizard asks before making changes. Rekey secrets here with [1Password](docs/operations.md#app-sign-ins) or on another workstation. New hosts default to `workstation`, plus `desktop` on Macs. On NixOS, keep `/etc/nixos` for recovery.

### Finish setup

1. Open a new login shell, `cd ~/dotfiles` and run `sudo tailscale up`. Keep the default hostname for MagicDNS.
2. On workstations, run `gh auth login -p ssh` if you skipped GitHub setup. Check [app sign-ins](docs/operations.md#app-sign-ins) and [macOS permissions](#macos-permissions) as needed.
3. Run `just doctor` to check SSH keys, secrets and workstation GitHub access.
4. Review, commit and push any changes to `modules/hosts/`, `.sops.yaml` and `secrets/` together. Run `just switch` on other hosts to trust the new keys.

### Raspberry Pi 5

Use the image, not the NixOS installer, for NVMe boot. On `aarch64-linux`, trust `nixos-raspberrypi.cachix.org` to avoid compiling the vendor kernel. Run `nix build .#nixosConfigurations.pi.config.system.build.sdImage` and flash the image to NVMe.

**Before first boot**, copy the registered host key pair to `/etc/ssh/ssh_host_ed25519_key{,.pub}` on `NIXOS_SD`. Boot, clone this repo to `~/dotfiles` and [finish setup](#finish-setup).

### macOS permissions

Kanata runs as root and won't prompt:

1. Allow the Karabiner driver in _General → Login Items & Extensions_.
2. In _Privacy & Security_, add `/usr/local/libexec/nix-kanata/kanata` to **Input Monitoring** and **Accessibility** using **+** then ⌘⇧G. Never use `/nix/store`. Repeat only if `/var/db/nix-kanata` is lost. Log: `~/Library/Logs/kanata.error.log`.

Approve background items and permission prompts for SketchyBar, OmniWM (AeroSpace on `macbook`), Espanso, Homerow, OpenLogi and Raycast. Log out and back in if the Spaces or Spotlight settings haven't changed.

## Daily use

Run `just` in `~/dotfiles` for the full [recipe list](justfile).

- `just switch` pulls, checks, builds and activates this host. Pass a target once if the hostname differs.
- `just switch-all` builds `origin/main` in parallel from a workstation and activates successful builds one at a time. Requires clean `main` checkouts that can fast-forward. Skips unreachable hosts.
- Servers rebuild from `main` at 04:40. This reverts unpushed switches. Run now with `sudo systemctl start nixos-upgrade`.

## Configuration

[Hosts](modules/hosts/) select [features](modules/features/) directly or through [profiles](modules/profiles/), without enable flags. Inspect one with `nix eval .#hosts.minipc.features --json`. Never copy another host’s `_hardware-configuration.nix`.

The [flake](modules/flake/) uses [flake-parts](https://flake.parts) and the [dendritic pattern](https://github.com/mightyiam/dendritic). Shared settings: [theme](modules/features/theme.nix) and [paths](modules/features/paths.nix).

**Don't edit `flake.nix`.** Change `flake-file.inputs` in the owning module and run `just write-flake`. Use `just update [input…]` to update the lockfile.

[SSH and SOPS](docs/operations.md#ssh-and-sops) · [Recovery](docs/operations.md#recovery) · [Manual updates](docs/operations.md#outside-nix)
