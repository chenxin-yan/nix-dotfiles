# dotfiles

One Nix flake for NixOS and Apple Silicon Macs. Home Manager configures the user account; NixOS or nix-darwin configures the system.

## Getting started

| Starting point | What to do |
| --- | --- |
| Mac or installed NixOS | [Run the onboarding wizard](docs/installation.md#onboard-an-installed-system) as your normal user. No `just` required. |
| Blank drive for `minipc` or `framework` | [Install with Disko](docs/installation.md#install-with-disko). **This erases the drive.** Set the login password before rebooting. |
| Raspberry Pi 5 | [Flash the Pi image](docs/installation.md#raspberry-pi-5). Skip the wizard. |
| Additional NixOS machine | Install NixOS normally, then [onboard](docs/installation.md#onboard-an-installed-system) under a unique host name. |

After activation, follow the [post-install checklist](docs/post-install.md) for your machine, including [macOS permissions](docs/post-install.md#macos-permissions) where applicable. Finish with `just doctor`.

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
- `just switch-all` deploys `origin/main` from a workstation. Hosts need clean `main` checkouts that can fast-forward. Unreachable hosts are skipped.
- `just update [input…]` regenerates the flake and updates the lockfile.

Servers [rebuild from `main`](docs/maintenance.md#nix-updates) at 04:40. This reverts unpushed switches.

## Guides

- [Installation](docs/installation.md) — provision a blank drive or adopt an installed system.
- [After onboarding](docs/post-install.md) — sign in, grant permissions and verify the machine.
- [Secrets and keys](docs/secrets.md) — manage access, rotate keys and [recover from loss](docs/secrets.md#recovery).
- [Maintenance](docs/maintenance.md) — update firmware, apps and expiring credentials outside Nix.
