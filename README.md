# dotfiles

Nix flake for my Macs (nix-darwin) and NixOS machines, with Home Manager for everything user-level. Built with [flake-parts](https://flake.parts) in the [dendritic pattern](https://github.com/mightyiam/dendritic) and themed with Catppuccin Mocha.

## How it works

### Features

A feature (`features.<name>`) keeps its `darwin`, `nixos` and `homeManager` parts in one file, plus the other features it `includes` and the flake inputs it uses (`flake-file.inputs`). `flake.nix` is generated from those by [flake-file](https://github.com/denful/flake-file); don't edit it, run `just write-flake`. There are no enable flags: a feature is on when a host selects it, directly or through a profile.

### Profiles

Profiles are features that select other features and hold no settings of their own, except OS-only settings in a platform. A host is its platform plus any combination of roles:

| Type                  | Profiles                           | Rule                                                        |
| --------------------- | ---------------------------------- | ----------------------------------------------------------- |
| `profiles/platforms/` | `darwin`, `nixos`                  | Added from `system`; may hold settings only that OS has     |
| `profiles/roles/`     | `server`, `workstation`, `desktop` | Any combination: runs unattended, I work on it, I sit at it |
| `profiles/blocks/`    | `base`, `fleet`, `development`     | Shared by roles; a host may add one directly                |

Roles overlap through `fleet` (maintenance, Tailscale, sshd), and a feature is selected once however many profiles include it. `desktop` lists both the macOS and Linux desktop features; each one does nothing on the other OS.

### Hosts

A host (`hosts.<name>`) sets its platform, login, selected features and any machine-only config, under the same `darwin`, `nixos` and `homeManager` keys a feature uses. The name is both the flake target and the hostname.

```nix
# modules/hosts/work-macbook.nix
hosts.work-macbook = {
  system = "aarch64-darwin";
  login = "chenxin-yan";
  features = with config.features; [ workstation desktop ]; # + darwin, from system
  exclude = with config.features; [ podman ]; # an exception to the roles
  darwin = { /* nix-darwin: state version, account */ };
  homeManager = { /* Home Manager: machine-only packages */ };
};
```

The machinery is in `modules/flake/features.nix` and `modules/flake/hosts.nix`. To see what a host runs: `nix eval .#hosts.<name>.features --json`.

## Setup

### Prerequisites

- **All machines**: [Nix](https://nixos.org/download/) with flakes enabled, and Git.
- **macOS**: an Apple Silicon Mac and the Xcode Command Line Tools (`xcode-select --install`). Don't install Homebrew yourself: nix-homebrew manages it.
- **NixOS**: already installed and booted, logged in as your normal user. Its `/etc/nixos` config is kept, not replaced.
- **Secrets**: your 1Password sign-in details (address, email, Secret Key, password), to re-encrypt the secrets for the new machine.

### Onboard a machine

```sh
nix-shell -p git --run 'git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles'
cd ~/dotfiles
bash scripts/onboard.sh
```

The wizard evaluates, builds and activates the machine, asking before every change; its stages are described at the top of `scripts/onboard.sh`. For a new machine it writes `modules/hosts/<name>/`, keeping NixOS's own `/etc/nixos` config under `_installed/`; a reinstalled machine reuses its host file. Before building, it declares the machine's SSH host key as the host's `hostKey` and offers to sign in to 1Password and run `just secrets-rekey`, so the machine can decrypt its secrets. A new Mac gets `workstation desktop` and a new NixOS machine `workstation`: add other roles to the host file afterwards, and commit the host file together with `.sops.yaml` and `secrets/`.

**Raspberry Pi (`pi`):** NixOS's installers can't boot a Pi 5 from NVMe, so it is installed by flashing its own image:

1. On an `aarch64-linux` builder (an Apple Silicon Mac alone is `aarch64-darwin`), trust the `nixos-raspberrypi.cachix.org` cache, or it compiles the vendor kernel itself. The Pi only gets that cache after its first switch.
2. Build `.#nixosConfigurations.pi.config.system.build.sdImage` and write it to the drive.
3. Before the first boot, with the drive still attached, copy the Pi's host key pair (the one declared as its `hostKey`) to `/etc/ssh/ssh_host_ed25519_key{,.pub}` on the `NIXOS_SD` partition. Otherwise it generates a new key on boot and can't decrypt its secrets.
4. Boot it and onboard it like any other machine.

### After install

Nix can't sign in to accounts, approve macOS permissions or join networks. Do these on each machine, then check with `just doctor`.

**Logins**

- Desktops: sign in to 1Password, then in _Settings → Developer_ (on a Mac, `open onepassword://settings/developers`) turn on **Integrate with 1Password CLI**. Machines without the app: `op account add` once. Only `just secrets-rekey` and `just secrets-edit` need it.
- The wizard gives a workstation its own `~/.ssh/id_ed25519`, declares it as the host's `sshKey` and, after activation, signs in with `gh` and adds it to GitHub. Commit and push the host file, then `just switch` the other machines so they accept it.
- `gh auth login` (unless the wizard did it) and the coding agents' own logins (pi, Claude Code, Codex).

**Network**

- Tailscale: `sudo tailscale up` to join the tailnet. Keep the machine's Tailscale name auto-generated from its hostname; `ssh <name>` relies on it.

**macOS permissions** (approve in System Settings when prompted)

- Karabiner driver extension (for kanata): _General → Login Items & Extensions_.
- kanata: _Privacy & Security → Input Monitoring_ and _→ Accessibility_. It runs as a root daemon, so don't wait for a prompt: click **+**, press ⌘⇧G, enter `/usr/local/libexec/nix-kanata/kanata` and switch it on in both lists. Grant that path, never a `/nix/store` one, which changes on every rebuild. launchd retries kanata every 10 s, so it starts on its own; `~/Library/Logs/kanata.error.log` says which permission is still missing. Grants survive rebuilds; redo them only if `/var/db/nix-kanata` (its signing key) is lost.
- OmniWM (needs macOS 26): _Privacy & Security → Accessibility_ and _→ Input Monitoring_; it asks at first launch. It also needs _Desktop & Dock → Mission Control → Displays have separate Spaces_ on, which nix-darwin sets; log out once if it was off.
- AeroSpace (the personal `macbook`, which isn't on macOS 26): _Privacy & Security → Accessibility_.
- Accessibility for espanso: _Privacy & Security_.
- Background items for sketchybar and the other agents: _General → Login Items & Extensions_.

## Daily use

### Commands

| Command                           | What it does                                                          |
| --------------------------------- | --------------------------------------------------------------------- |
| `just switch`                     | Pull, rebuild and activate this machine (checks its host entry and that `flake.nix` is current) |
| `just switch <target>`            | Same, once, for a machine whose hostname doesn't match its target yet |
| `just update [input…]`            | Regenerate `flake.nix`, then update all inputs or the named ones      |
| `just write-flake`                | Regenerate `flake.nix` after changing a module's `flake-file.inputs`  |
| `just clean`                      | Garbage-collect with this host's retention, then optimise the store   |
| `just fmt`                        | Format Nix files                                                      |
| `just doctor`                     | Check this machine's secrets, login key and GitHub access             |
| `just secret-set <name>`          | Set or rotate one secret, from a hidden prompt or stdin               |
| `just secrets-edit <name>`        | Edit one secret in `$EDITOR`                                          |
| `just secrets-status [host]`      | List each secret, when it was last set and the hosts that read it     |
| `just secrets-rekey`              | Re-encrypt each secret for the hosts that declare it now              |
| `just ssh-rotate`                 | Replace this workstation's login key, in its host file and on GitHub  |

### Secrets

Each secret is one encrypted file, `secrets/<name>.yaml`. Who can read it is never listed by hand: it is encrypted for the admin key (the 1Password document `sops-admin`) and for every host whose configuration declares `sops.secrets.<name>`. A host decrypts its secrets at activation with its SSH host key, declared as `hosts.<name>.hostKey`. `just switch` and `just doctor` fail, naming the secret, when a file's readers aren't the hosts that declare it.

- **Add one:** include `secrets` in the feature, declare `sops.secrets.<name>.owner = host.login;` in its `darwin` and `nixos` parts, and have the program read `osConfig.sops.secrets.<name>.path` when it runs. Never read the value during evaluation; it would end up in the Nix store. Then `just secret-set <name>` and commit.
- **Rotate one:** `just secret-set <name>` (or `… | just secret-set <name>` for a file's worth of lines), commit and push, then `just switch` the hosts `just secrets-status` lists for it. Setting needs no 1Password: encrypting only uses the readers' public keys.
- **Give a host a secret, or take one away:** change which features the host selects, `just secrets-rekey`, commit. Rekeying needs 1Password.
- **A new machine, or a new host key:** the onboarding wizard writes `hostKey` and rekeys. By hand: set `hostKey` in the host file to the machine's `/etc/ssh/ssh_host_ed25519_key.pub`, `just secrets-rekey`, then commit and push before its first switch.
- **A machine is lost:** note what `just secrets-status <host>` lists, delete its host file, `just secrets-rekey`, commit, and rotate those secrets with their providers. Old versions stay readable to it in this public history.
- **The admin key is lost:** create a new one. This prints only its public half; put it in `admin` in `modules/flake/sops.nix`.

  ```sh
  nix shell nixpkgs#age -c sh -c 'age-keygen 2>/dev/null | op document create - --title sops-admin --file-name keys.txt >/dev/null && op document get sops-admin | age-keygen -y'
  ```

  Then re-encrypt with host keys: each machine can do the secrets it reads, so repeat this on machines until `just doctor` passes, and set again any secret whose readers are all gone. If the old key was stolen rather than lost, also `sops rotate --in-place` each file.

  ```sh
  install -m 0644 "$(nix build --no-link --print-out-paths .#sops-config)" .sops.yaml
  key="$(sudo "$(command -v ssh-to-age)" -private-key -i /etc/ssh/ssh_host_ed25519_key)"
  for name in $(just secrets-status "$(hostname)" | awk '{ print $2 }'); do SOPS_AGE_KEY="$key" sops updatekeys --yes "secrets/$name.yaml"; done
  unset key
  ```

### Keys

| Key | Where it lives | What it does |
| --- | --- | --- |
| Personal key | 1Password only; public half is `personalKey` in `modules/features/system/sshd.nix` | Logs in to every machine: from the phone, and when a machine's own key is gone |
| Login key, one per workstation | `~/.ssh/id_ed25519`, no passphrase; public half is the host's `sshKey` | Logs in to every machine and pushes to GitHub without a prompt, so it works the same over SSH, mosh and in a multiplexer |
| Host key, one per machine | `/etc/ssh/ssh_host_ed25519_key`, root only; public half is the host's `hostKey` | Identifies the machine (pinned in `known_hosts`) and decrypts the secrets it declares |
| Admin key | 1Password document `sops-admin`; public half is `admin` in `modules/flake/sops.nix` | Reads every secret, which is what rekeying and editing need |

A host has a login key exactly when it selects the `workstation` role; evaluation fails otherwise. So what each party can do follows from roles, not from a list of machines:

| | You, with 1Password | Anything running as you on a workstation | Anything on a host that isn't one |
| --- | --- | --- | --- |
| Read secrets | All | Those the host declares | Those the host declares |
| Change who reads a secret | Yes | No | No |
| Log in to other machines, push to GitHub | Yes | Yes | No |
| Change what servers run (they rebuild from `main` nightly), including a secret's value | Yes | Yes, by pushing | No |

- **Rotate a login key:** `just ssh-rotate` on that workstation, commit and push; the other machines accept the new key after their next switch. Anything outside these machines and GitHub that trusted the old key needs the new one.
- **Rotate the personal key:** create the new key in 1Password, replace `personalKey`, add it to GitHub, and switch every machine before deleting the old one.

### Outside Nix

Nix doesn't update these; check them every few months.

| Where            | What                                                       | How                                                                                                                                                                                     |
| ---------------- | ---------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Macs             | macOS and Mac firmware                                     | System Settings → Software Update                                                                                                                                                       |
| Macs             | Homebrew packages (activation installs but never upgrades) | `brew update && brew upgrade`                                                                                                                                                           |
| Machines with pi | pi's npm extensions, which aren't version-pinned           | `pi update --extensions`                                                                                                                                                                |
| framework        | BIOS and device firmware, through fwupd                    | `fwupdmgr refresh && fwupdmgr update`                                                                                                                                                   |
| minipc           | BIOS (GEEKOM A6; not on fwupd)                             | Download from GEEKOM's support site and flash by hand                                                                                                                                   |
| pi               | Bootloader EEPROM, a flash chip outside any disk           | From the dotfiles checkout, `nix shell --inputs-from . nixpkgs#raspberrypi-eeprom -c sudo rpi-eeprom-update -a`, then reboot. Its images come from the locked nixpkgs, so they may lag. |

### Things to know

- **`git add` new files before switching.** Git-backed flakes don't see untracked files.
- **Servers switch themselves.** NixOS hosts with `auto-upgrade` (the `server` role) pull their `~/dotfiles` and rebuild from `main` on GitHub nightly at 04:40, so a switch of unpushed changes lasts until then. `sudo systemctl start nixos-upgrade` runs it now.
- **SSH accepts only keys declared in Nix.** No passwords, no root, and `~/.ssh/authorized_keys` is ignored. Every machine accepts the personal key and each workstation's `sshKey` (see [Keys](#keys)), so a workstation reaches any machine as `ssh <name>`, with its host key pinned from its `hostKey`.
- **Homebrew removes what isn't declared.** Activation runs with `cleanup = "zap"`, so declare casks in the feature they belong to (`darwin.homebrew.casks`).
- **Some config is linked, not copied.** Edits to the Neovim, niri and Noctalia configs, OmniWM's `settings.toml`, and the zsh and herdr scripts apply without a rebuild.
- **`nix flake check` fails on a Mac.** Evaluating `framework` and `minipc` needs an `x86_64-linux` builder, and it doesn't cover the Macs anyway. To check a Mac's config without switching: `nix eval .#darwinConfigurations.<name>.config.system.build.toplevel.drvPath`.

## Making changes

### Add a feature

Create a file under `modules/features/<group>/` with the parts it needs:

```nix
# modules/features/gui/todoist.nix
{
  features.todoist = {
    darwin.homebrew.casks = [ "todoist-app" ];
    homeManager = { pkgs, ... }: {
      home.packages = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.todoist-electron ];
    };
  };
}
```

Then add it to a role's or block's `includes`, or to a host's `features`. Related features can nest: `agents/` owns shared skills and agent tools, and includes the separate `pi` feature in `agents/pi/`; `exclude = [ pi ]` leaves the other agents available.

### Leave a feature out on one host

Add it to that host's `exclude`, as `work-macbook` does with `podman`.

### Add a machine

Run the wizard, or copy an existing host file. Never reuse another machine's hardware configuration.

### Find where something is configured

`features.<name>` is defined in the file with that name under `modules/features/`, e.g. `features.tailscale` → `system/tailscale.nix`. Profiles are the exception: `features.workstation` → `modules/profiles/roles/workstation.nix`. The theme is in `theme.nix`, and shared paths and environment variables are in `paths.nix`.
