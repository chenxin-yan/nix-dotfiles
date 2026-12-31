# dotfiles

One Nix flake for NixOS and Apple Silicon Macs, with Home Manager and nix-darwin.

## Getting started

| Starting point | What to do |
| --- | --- |
| Mac or installed NixOS | [Run the onboarding wizard](docs/installation.md#onboard-an-installed-system) as your normal user. No `just` required. |
| Blank drive for x86 NixOS | [Install with Disko](docs/installation.md#install-with-disko) using the host’s declared layout. **This erases the drive.** |
| Raspberry Pi 5 | [Flash the Pi image](docs/installation.md#raspberry-pi-5). Skip the wizard. |

After activation, follow the [checklist for your roles](docs/post-install.md), grant [macOS permissions](docs/post-install.md#macos-permissions) if needed and run `just doctor`.

## Architecture

The flake uses [flake-parts](https://flake.parts) and the [dendritic pattern](https://github.com/mightyiam/dendritic). Each feature keeps its system and user settings together.

| Layer | What belongs here |
| --- | --- |
| [Hosts](modules/hosts/) | One machine’s `system`, `login`, public keys, feature selection and hardware settings. The host name is the flake target. |
| [Profiles](modules/profiles/) | Platform defaults, roles (`workstation`, `desktop`, `server`) and shared groups of features. |
| [Features](modules/features/) | One tool or service, with `nixos`, `darwin` and `homeManager` settings as needed. |
| [Flake](modules/flake/) | Host construction, feature selection, secret recipients and generated flake inputs. |

A host selects features directly or through a profile. `system` selects the platform. The [resolver](modules/flake/features.nix) follows `includes`, removes duplicates and honors `exclude` even for indirect selections. No separate enable flags.

For example, [`minipc`](modules/hosts/minipc/default.nix) selects both [`server`](modules/profiles/roles/server.nix) and [`workstation`](modules/profiles/roles/workstation.nix). To see everything it gets:

```sh
nix eval .#hosts.minipc.features --json
```

### Add a feature

1. Define `features.<name>` under `modules/features/<group>/`. See [Todoist](modules/features/gui/todoist.nix) for a Mac cask and a Linux package in one file.
2. Select it on a host or add it to a profile’s `includes`. Stage new files so Git-backed flakes see them.
3. If it needs a flake input, declare `flake-file.inputs` alongside the feature and run `just write-flake`. **Don’t edit `flake.nix` by hand.**

Shared settings: [theme](modules/features/theme.nix) and [paths](modules/features/paths.nix).

## Daily use

Run `just` in `~/dotfiles` for the full [recipe list](justfile).

- `just switch [target]` pulls, checks, builds and activates this host. Pass a target once if the hostname differs. On Macs, activation removes undeclared Homebrew packages and may delete cask data.
- See [Nix updates](docs/maintenance.md#nix-updates) for `just update` and `just switch-all`. Nightly server upgrades redeploy `main`, replacing local activations.

## Guides

- [Installation](docs/installation.md) — provision a blank drive or adopt an installed system.
- [After onboarding](docs/post-install.md) — sign in, grant permissions and verify the machine.
- [Secrets and keys](docs/secrets.md) — manage access, rotate keys and [recover from loss](docs/secrets.md#recovery).
- [Maintenance](docs/maintenance.md) — update firmware, apps and expiring credentials outside Nix.
