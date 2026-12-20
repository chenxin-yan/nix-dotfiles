# Installation

- **Mac or installed NixOS:** [onboard](#onboard-an-installed-system) without partitioning.
- **Blank x86 drive:** [check the layout and install with Disko](#install-with-disko).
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

## Install with Disko

**Installing erases the drive.** First declare the host’s hardware and [Disko](https://github.com/nix-community/disko) layout: separate EFI partition, LUKS2 root and a swapfile inside it. Use unique partition IDs and SSH keys. Keep the recovery passphrase off-device.

The example targets [`framework`](../modules/hosts/framework/_disko.nix). For [`minipc`](../modules/hosts/minipc/_disko.nix), set `host=minipc` and prepare the separate [LAN unlock key](#minipc-lan-unlock) first. Both hosts need a way to reach the firmware and recover if the network fails.

### Prepare

On Framework, temporarily turn off **Enforce Secure Boot** for the trusted installer and [unsigned first boot](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/explanation/automatic-provisioning.md). This alone doesn't put the firmware in Setup Mode.

Boot a trusted NixOS USB in UEFI mode and connect to the network. Open a root shell with `sudo -i`. If Git or `jq` is missing, run `nix-shell -p git jq`. Stay in this Bash session through password setup.

```bash
export NIX_CONFIG='extra-experimental-features = nix-command flakes'
git clone https://github.com/chenxin-yan/nix-dotfiles dotfiles || exit 1
cd dotfiles || exit 1
```

1. Compare `nixos-generate-config --show-hardware-config --no-filesystems` with [the host config](../modules/hosts/). `_disko.nix` and the [shared EFI layout](../modules/features/system/disko.nix) own the mounts.
2. Put the registered SSH host key pair in `/run/ssh_host_ed25519_key{,.pub}` (root-owned, private key mode `600`). If you need a new pair, run `ssh-keygen -t ed25519 -N '' -C '' -f /run/ssh_host_ed25519_key`. In that case, register **only the public key** as `hostKey`, [rekey SOPS](secrets.md#change-secret-readers) and refresh this checkout before proceeding.
3. Disconnect other disks with matching partition UUIDs. For `minipc`, also disconnect any other disk with the `minipc-root` partition label. Disko and the initrd select that partition by label, even if the UUIDs differ.

### Minipc LAN unlock

For a **fresh install only**, create a separate Ed25519 key in the installer's RAM:

```bash
ssh-keygen -t ed25519 -N '' -C minipc-unlock -f /run/minipc-ssh-ed25519
```

Before previewing, copy the type and key from `/run/minipc-ssh-ed25519.pub` over a trusted connection. Save `minipc-unlock ssh-ed25519 <base64-key>` as one line without a comment in `~/.ssh/minipc-unlock.known_hosts` on the personal Mac. The preview asks for that public line from the Mac.

Never reuse the normal SSH host key: the initrd is on the unencrypted EFI partition. Keep the dedicated private key at `/etc/secrets/initrd/minipc-ssh-ed25519` on the installed system for future builds.

### Preview and install

Use `ls -l /dev/disk/by-id/` to identify the **whole drive**, not a partition. The preview checks the layout, host key and build, not the physical drive. Running Disko directly skips these checks.

```bash
lsblk -o NAME,MODEL,SERIAL,SIZE,PARTUUID,PARTLABEL,MOUNTPOINTS
host=framework  # Replace with minipc on the mini PC.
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
if [[ $host == minipc ]]; then
  early=/run/minipc-ssh-ed25519
  [[ -f $early && ! -L $early && $(stat -c %u:%a "$early") == 0:600 ]] || exit 1
  early_pub=$(ssh-keygen -y -P '' -f "$early") || exit 1
  early_pub=$(cut -d' ' -f1,2 <<< "$early_pub")
  read -r -p 'Paste the public minipc-unlock line pinned on the Mac: ' pin || exit 1
  [[ $early_pub == 'ssh-ed25519 '* && $early_pub != "$pub" && $pin == "minipc-unlock $early_pub" ]] || exit 1
  args+=(--extra-files "$early" /etc/secrets/initrd/minipc-ssh-ed25519)
else
  # Keep hibernation off until we measure Framework's new swapfile.
  args+=(--system-config '{"boot":{"kernelParams":["noresume"]},"systemd":{"sleep":{"settings":{"Sleep":{"AllowHibernation":false}}}}}')
fi
nix run --inputs-from . disko#disko-install -- --dry-run "${args[@]}"
```

**Installing erases the drive.** After a successful preview, verify `$host`, the whole drive and the absence of conflicting IDs or labels with `lsblk -o NAME,MODEL,SERIAL,SIZE,PARTUUID,PARTLABEL`. Rerun the `nix run` command without `--dry-run`.

### Set the login password before rebooting

Disko unmounts the system without setting a password for local login or sudo. Remount the installed root:

```bash
mount --mkdir "$root" "$target" &&
  nixos-enter --root "$target" -c 'passwd cyan' &&
  umount "$target"
```

Reboot only after the password change and unmount succeed. Unlock with the LUKS passphrase. Log in as `cyan` and check `sudo -v`.

### Minipc first boot

Unlock [over Ethernet](maintenance.md#unlock-minipc-over-ethernet). Confirm that `prepare-sb-auto-enroll.service` succeeded. **Do not enable Secure Boot with only the factory keys**: the firmware may reject the newly signed loader. At a local console or KVM, use the A6 firmware's Setup Mode procedure. Disabling Secure Boot alone does not enter Setup Mode. Keep the vendor and Microsoft keys. After systemd-boot enrolls the prepared keys, verify enforcement and [check the effective TPM policy](#before-tpm-enrollment). Keep LAN unlock available for recovery.

### Framework first boot

1. Lanzaboote generates keys and signs the boot files. Confirm `systemctl status prepare-sb-auto-enroll.service` shows a successful run.
2. Reboot into firmware. **Do not select “Erase all Secure Boot Settings”.** Follow [Framework’s manual Setup Mode steps](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md#framework-devices-enter-setup-mode), save and boot the installed drive. `systemd-boot` enrolls the keys automatically.
3. Enable **Enforce Secure Boot** if needed, then reboot.

### Before TPM enrollment

Test the recovery passphrase first. Confirm `bootctl status` shows `Secure Boot: enabled (user)` and a measured UKI. Run `sudo /run/current-system/systemd/lib/systemd/systemd-pcrlock is-supported` and require `yes`.

A successful service run can still omit measurements. Check the effective policy for firmware (PCR 0), boot code (4) and Secure Boot policy (7):

```sh
sudo cat /var/lib/systemd/pcrlock.json | jq -e '[.pcrValues[].pcr] | unique == [0,4,7]'
```

If any check fails or the command doesn't print `true`, **keep passphrase unlock**. Inspect `journalctl -b -u systemd-pcrlock-make-policy.service`.

[Lanzaboote recommends a PIN](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/how-to-guides/enable-measured-boot.md) for attended workstations. Without one, a stolen machine can still boot to the login screen. For either host, bind the TPM token to the PCRLock policy **and** SHA-256 PCR 15 at zero, as in the [Framework example](../modules/hosts/framework/default.nix). Use the actual LUKS device. Never put the disk unlock key on the EFI partition or in the Nix store.

### Finish onboarding

On either machine, log in as `cyan` and run `git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles`.

- **Minipc:** go straight to [activation](#activation). Hibernation stays disabled. Do not measure or set a resume offset.
- **Framework:** measure the swapfile before activation.

#### Hibernation

**Framework only.** On the laptop, check `swapon --show` and run `sudo filefrag -v -b4096 /var/lib/swapfile`. In the checkout, set [Framework’s `resume_offset`](../modules/hosts/framework/_disko.nix) to the first physical page for logical page 0.

#### Activation

On either machine, run `cd ~/dotfiles && bash scripts/onboard.sh`. Reboot after activation.

- **Minipc:** complete the [workstation](post-install.md#workstations) and [server](post-install.md#servers) checks.
- **Framework:** complete the [Framework checks](post-install.md#framework) before hibernating.

Then [finish setup](post-install.md).

## Raspberry Pi 5

Flash the `pi` image for NVMe boot. It includes the host configuration and uses **unencrypted storage**.

1. On an `aarch64-linux` builder, trust `nixos-raspberrypi.cachix.org` to avoid compiling the vendor kernel. From the repo root, run `nix build .#nixosConfigurations.pi.config.system.build.sdImage`.
2. **Flashing overwrites the drive.** Verify the target, then flash the image to NVMe.
3. **Before first boot**, copy the [registered SSH host key pair](secrets.md#ssh-and-sops) to `/etc/ssh/ssh_host_ed25519_key{,.pub}` on `NIXOS_SD`. The private key must be root-owned and mode `600`.
4. Boot and clone this repo to `~/dotfiles` as `cyan`. Skip `onboard.sh` and [finish setup](post-install.md).
