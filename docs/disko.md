# Install NixOS on `minipc` or `framework`

Use [Disko](https://github.com/nix-community/disko) only for a blank drive on one of these hosts. Already installed? [Onboard without partitioning](../README.md#onboard).

- **minipc:** root and swap are unencrypted. Anyone with the drive can read the data and SSH keys.
- **framework:** keep the LUKS passphrase off-device. Temporarily turn off **Enforce Secure Boot** for the trusted installer and [unsigned first boot](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/explanation/automatic-provisioning.md). This alone doesn't put the firmware in Setup Mode.

## Prepare

Boot a trusted NixOS USB in UEFI mode. From the repository root, use the same root Bash shell throughout. You need Git, `jq` and flakes enabled.

1. Compare `nixos-generate-config --show-hardware-config --no-filesystems` with [the host config](../modules/hosts/). `_disko.nix` and the [shared EFI layout](../modules/features/system/disko.nix) own the mounts.
2. Put the SSH host key pair in `/run/ssh_host_ed25519_key{,.pub}` (root-owned, private key mode `600`). Never put private keys in Git. For a new pair, update `hostKey`, [rekey SOPS](operations.md#change-secret-readers) and refresh the checkout first.
3. Disconnect disks with matching partition UUIDs. The layout reuses the IDs declared for this host.

## Preview and install

Choose the **whole drive** by ID. The preview builds the system but doesn't validate the drive.

```bash
lsblk -o NAME,MODEL,SERIAL,SIZE,PARTUUID,MOUNTPOINTS
host=minipc  # or framework
disk=/dev/disk/by-id/REPLACE-ME
key=/run/ssh_host_ed25519_key
src=$(nix flake prefetch --json . | jq -er .storePath) || exit 1
pub=$(ssh-keygen -y -P '' -f "$key" | cut -d' ' -f1,2)
[[ -n $pub && $pub == "$(cut -d' ' -f1,2 "$key.pub")" &&
   $pub == "$(nix eval --raw "$src#hosts.$host.hostKey")" ]] || exit 1
target=$(mktemp -d /run/disko.XXXXXXXX) || exit 1
args=(--flake "$src#$host" --disk system "$disk" --mount-point "$target" --write-efi-boot-entries
      --extra-files "$key" /etc/ssh/ssh_host_ed25519_key
      --extra-files "$key.pub" /etc/ssh/ssh_host_ed25519_key.pub)
if [[ $host == framework ]]; then
  # Keep hibernation off until we measure the new swapfile.
  args+=(--system-config '{"boot":{"kernelParams":["noresume"]},"systemd":{"sleep":{"settings":{"Sleep":{"AllowHibernation":false}}}}}')
fi
nix run --inputs-from . disko#disko-install -- --dry-run "${args[@]}"
```

**Installing erases the drive.** After a successful preview, verify `$host` and `lsblk -o NAME,MODEL,SERIAL,SIZE "$disk"`. Rerun the `nix run` command without `--dry-run`.

## Set the login password before rebooting

Disko unmounts the system without setting a password for local login or sudo. Remount the installed root:

```bash
root=$(nix eval --raw "$src#nixosConfigurations.$host.config.fileSystems.\"/\".device")
mount --mkdir "$root" "$target" &&
  nixos-enter --root "$target" -c 'passwd cyan' &&
  umount "$target"
```

Reboot only after the password change and unmount succeed. On Framework, unlock with the LUKS passphrase. Log in as `cyan` and check `sudo -v`.

- **minipc:** [onboard](../README.md#onboard) under the same host name.
- **framework:** complete the steps below before enabling hibernation.

## Framework first boot

1. Lanzaboote generates keys and signs the boot files. Confirm `systemctl status prepare-sb-auto-enroll.service` shows a successful run.
2. Reboot into firmware. **Do not select “Erase all Secure Boot Settings”.** Follow [Framework’s manual Setup Mode steps](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/getting-started/enable-secure-boot.md#framework-devices-enter-setup-mode), save and boot the installed drive. `systemd-boot` enrolls the keys automatically.
3. Enable **Enforce Secure Boot** if needed. Confirm `bootctl status` shows `Secure Boot: enabled (user)` before [TPM enrollment](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/how-to-guides/enable-measured-boot.md). Keep the PCR 15 binding in [`default.nix`](../modules/hosts/framework/default.nix).
4. Run `git clone https://github.com/chenxin-yan/nix-dotfiles ~/dotfiles` as `cyan`. Before activation, check `swapon --show` and run `sudo filefrag -v -b4096 /var/lib/swapfile`. In the new checkout, set [`resume_offset`](../modules/hosts/framework/_disko.nix) to the first physical page for logical page 0. Remeasure if you recreate the swapfile.
5. Run `cd ~/dotfiles && bash scripts/onboard.sh` and reboot after activation. Before hibernating, check that `/sys/power/resume_offset` matches that page and `/sys/power/resume` matches `lsblk -dnro MAJ:MIN /dev/mapper/cryptroot`. Then [finish setup](../README.md#finish-setup).
