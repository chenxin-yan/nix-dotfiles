# Installation

- **Mac or installed NixOS:** [onboard](#onboard-an-installed-system) without partitioning.
- **Blank x86 drive:** check the [encryption policy](#encryption-policy) before installing.
- **Raspberry Pi 5:** [flash the image](#raspberry-pi-5).

Use one host name per machine. Never copy another host’s `_hardware-configuration.nix`.

## Onboard an installed system

Use your normal account with [Nix](https://nixos.org/download/), Git and sudo access. The [wizard](../scripts/onboard.sh) enables flakes for its commands. You don’t need `just` or `nh` yet.

- **Apple Silicon Mac:** install the Xcode tools with `xcode-select --install`. Let nix-homebrew manage Homebrew. **Activation removes undeclared packages and may delete cask data.**
- **NixOS:** if Git is missing, start `nix-shell -p git` first. For a new host, the wizard copies a conventional `/etc/nixos` config into `_installed/`. Keep the original for recovery. An independent flake needs a manual port.

```sh
git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles &&
  cd ~/dotfiles &&
  bash scripts/onboard.sh
```

If you already have the checkout, skip the clone. Select the registered name for this machine or create a new one. New hosts get `workstation`, plus `desktop` on Macs.

The wizard asks before writes, builds and activation. To [rekey secrets](secrets.md#change-secret-readers), sign in to 1Password here or use another workstation. For your first machine, choose local sign-in.

Once activation succeeds, [finish setup](post-install.md).

## Encryption policy

For new x86 NixOS machines, declare a LUKS2 root in [Disko](https://github.com/nix-community/disko). Put the swapfile inside it. Keep the EFI partition separate and the recovery passphrase off-device. Secure Boot verifies boot files; it doesn't encrypt the disk.

- **Framework** already uses this layout. Follow the instructions below.
- **Mini PC:** [the installed layout](../modules/hosts/minipc/_disko.nix) describes the current unencrypted root and swap partition. **Do not use it for a fresh install.** A rebuild cannot encrypt an existing filesystem. See [the cutover prerequisites](maintenance.md#mini-pc-encryption).
- **Raspberry Pi:** the [board image](#raspberry-pi-5) uses unencrypted storage. It needs its own boot and recovery plan; the x86 procedure doesn't apply.

## Install with Disko

**Installing erases the selected drive.** This procedure targets Framework. Temporarily turn off **Enforce Secure Boot** for the trusted installer and [unsigned first boot](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/explanation/automatic-provisioning.md). This alone doesn't put the firmware in Setup Mode.

### Prepare

Boot a trusted NixOS USB in UEFI mode and connect to the network. Open a root shell with `sudo -i`. If Git or `jq` is missing, run `nix-shell -p git jq`. Stay in this Bash session through password setup.

```bash
export NIX_CONFIG='extra-experimental-features = nix-command flakes'
git clone https://github.com/chenxin-yan/nix-dotfiles dotfiles || exit 1
cd dotfiles || exit 1
```

1. Compare `nixos-generate-config --show-hardware-config --no-filesystems` with [the host config](../modules/hosts/). `_disko.nix` and the [shared EFI layout](../modules/features/system/disko.nix) own the mounts.
2. Put the registered SSH host key pair in `/run/ssh_host_ed25519_key{,.pub}` (root-owned, private key mode `600`). If you need a new pair, run `ssh-keygen -t ed25519 -N '' -C '' -f /run/ssh_host_ed25519_key`. In that case, register **only the public key** as `hostKey`, [rekey SOPS](secrets.md#change-secret-readers) and refresh this checkout before proceeding.
3. Disconnect disks with matching partition UUIDs. The layout reuses the IDs declared for this host.

### Preview and install

Use `ls -l /dev/disk/by-id/` to identify the **whole drive**, not a partition. The preview below checks the declared layout, host key and build, not the physical drive. Don’t bypass it by running Disko directly: it will also accept the legacy plaintext layout.

```bash
lsblk -o NAME,MODEL,SERIAL,SIZE,PARTUUID,MOUNTPOINTS
host=framework
disk=/dev/disk/by-id/REPLACE-ME
key=/run/ssh_host_ed25519_key
src=$(nix flake prefetch --json . | jq -er .storePath) || exit 1
root=$(nix eval --raw "$src#nixosConfigurations.$host.config" --apply 'c:
  assert c.disko.devices.disk.system.content.partitions.root.content.type == "luks";
  assert builtins.all (s: s.device == "/var/lib/swapfile") c.swapDevices;
  c.fileSystems."/".device') || exit 1
[[ $root == /dev/mapper/cryptroot && ! -e $root ]] || exit 1
pub=$(ssh-keygen -y -P '' -f "$key" | cut -d' ' -f1,2)
[[ -n $pub && $pub == "$(cut -d' ' -f1,2 "$key.pub")" &&
   $pub == "$(nix eval --raw "$src#hosts.$host.hostKey")" ]] || exit 1
target=$(mktemp -d /run/disko.XXXXXXXX) || exit 1
args=(--flake "$src#$host" --disk system "$disk" --mount-point "$target" --write-efi-boot-entries
      --extra-files "$key" /etc/ssh/ssh_host_ed25519_key
      --extra-files "$key.pub" /etc/ssh/ssh_host_ed25519_key.pub)
# Keep hibernation off until we measure the new swapfile.
args+=(--system-config '{"boot":{"kernelParams":["noresume"]},"systemd":{"sleep":{"settings":{"Sleep":{"AllowHibernation":false}}}}}')
nix run --inputs-from . disko#disko-install -- --dry-run "${args[@]}"
```

**Installing erases the drive.** After a successful preview, verify `$host` and `lsblk -o NAME,MODEL,SERIAL,SIZE "$disk"`. Rerun the `nix run` command without `--dry-run`.

### Set the login password before rebooting

Disko unmounts the system without setting a password for local login or sudo. Remount the installed root:

```bash
mount --mkdir "$root" "$target" &&
  nixos-enter --root "$target" -c 'passwd cyan' &&
  umount "$target"
```

Reboot only after the password change and unmount succeed. Unlock with the LUKS passphrase. Log in as `cyan` and check `sudo -v`.

### Framework first boot

1. Lanzaboote generates keys and signs the boot files. Confirm `systemctl status prepare-sb-auto-enroll.service` shows a successful run.
2. Reboot into firmware. **Do not select “Erase all Secure Boot Settings”.** Follow [Framework’s manual Setup Mode steps](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md#framework-devices-enter-setup-mode), save and boot the installed drive. `systemd-boot` enrolls the keys automatically.
3. Enable **Enforce Secure Boot** if needed. Confirm `bootctl status` shows `Secure Boot: enabled (user)` before [TPM enrollment](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/how-to-guides/enable-measured-boot.md). Keep the PCR 15 binding in [`default.nix`](../modules/hosts/framework/default.nix).
4. Run `git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles` as `cyan`. Before activation, check `swapon --show` and run `sudo filefrag -v -b4096 /var/lib/swapfile`. In the new checkout, set [`resume_offset`](../modules/hosts/framework/_disko.nix) to the first physical page for logical page 0. Remeasure if you recreate the swapfile.
5. Run `cd ~/dotfiles && bash scripts/onboard.sh`. Reboot after activation, then [finish setup](post-install.md). Complete the [Framework checks](post-install.md#framework) before hibernating.

## Raspberry Pi 5

Use the `pi` image for NVMe boot, not the NixOS installer. The image already contains the host configuration.

1. On an `aarch64-linux` builder, trust `nixos-raspberrypi.cachix.org` to avoid compiling the vendor kernel. From the repo root, run `nix build .#nixosConfigurations.pi.config.system.build.sdImage`.
2. **Flashing overwrites the drive.** Verify the target, then flash the image to NVMe.
3. **Before first boot**, copy the [registered SSH host key pair](secrets.md#ssh-and-sops) to `/etc/ssh/ssh_host_ed25519_key{,.pub}` on `NIXOS_SD`. The private key must be root-owned and mode `600`.
4. Boot and clone this repo to `~/dotfiles` as `cyan`. Skip `onboard.sh` and [finish setup](post-install.md).
