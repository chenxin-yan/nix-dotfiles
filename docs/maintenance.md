# Maintenance

Run repo commands from `~/dotfiles`. For first-time sign-ins and permissions, use the [post-install checklist](post-install.md).

## Nix updates

- Run `just update [input…]` to regenerate `flake.nix` and update the lockfile. Review the diff and test with `just switch` before publishing.
- From a workstation, `just switch-all` builds one `origin/main` revision across the fleet, then activates successful builds one at a time. It skips unreachable hosts and reports other failures. Each checkout must be on clean `main` and able to fast-forward.
- **Servers** (`minipc`, `pi`) rebuild from `main` at 04:40. Unpushed local switches won't survive the next upgrade. Trigger it with `sudo systemctl start nixos-upgrade`. Check `systemctl status nixos-upgrade.service` or `journalctl -u nixos-upgrade.service` if it fails.
- Run `just clean` to collect old generations and optimize the store. Keep a known-good generation until you've verified the new one.

## Outside Nix

| Where | What to update |
| --- | --- |
| Macs | Use _System Settings → Software Update_ for macOS and firmware. Run `brew update && brew upgrade` for Homebrew. |
| Workstations | Run `pi update --extensions` for unpinned npm extensions. |
| Framework | Have the LUKS passphrase from 1Password ready **before** `fwupdmgr refresh && fwupdmgr update`. Expect a passphrase prompt on the next boot while the TPM policy updates. Verify automatic unlock on the following boot. Hold Space at power-on for the boot menu or BIOS. |
| Mini PC (GEEKOM A6) | Download the BIOS for the exact model from GEEKOM support and follow the vendor's flashing instructions. |
| Raspberry Pi 5 | Run `nix shell --inputs-from . nixpkgs#raspberrypi-eeprom -c sudo rpi-eeprom-update -a`, then reboot. |

## Mini PC encryption

`minipc` currently mounts plain ext4 and a separate unencrypted swap partition. Physical access exposes the workstation login key and the host key that decrypts SOPS secrets. **Do not use the current Disko layout for a new installation.** Changing Nix alone cannot encrypt this disk.

Plan an attended cutover:

1. Test restoring a backup, including SSH identities and access to secrets. Have a local console, recovery media and an off-device LUKS passphrase. SSH won’t work while root is locked.
2. Prepare a separate revision with a 1 GiB EFI partition, LUKS2 → `/dev/mapper/cryptroot` → ext4, and a 9 GiB swapfile on that filesystem. No separate swap partition or hibernation. Test on a **spare drive** with the original disconnected.
3. Exclude `config.features.auto-upgrade` on the trial host. [Nightly upgrades](#nix-updates) follow `main`, not the checked-out branch. Don’t deploy the new boot target to the old installation.
4. Follow the mini PC vendor’s firmware instructions, not Framework’s. [Check the measured boot policy](#before-tpm-enrollment) on the actual hardware.
5. Check the root mapper, swap, SSH, cold boot, reboot after a rebuild and passphrase fallback. Keep the original drive offline. Re-enable automatic upgrades only once the verified layout is on `main` and the new host uses it.

### Before TPM enrollment

Test the recovery passphrase and boot the signed system first. Require `yes` from `sudo /run/current-system/systemd/lib/systemd/systemd-pcrlock is-supported` and `bootctl status` showing `Secure Boot: enabled (user)` and a measured UKI.

A successful service run alone isn't enough: systemd can drop PCRs it cannot predict. Verify that the effective policy covers firmware (0), boot code (4) and Secure Boot policy (7):

```sh
sudo cat /var/lib/systemd/pcrlock.json | jq -e '[.pcrValues[].pcr] | unique == [0,4,7]'
```

Only proceed with [TPM enrollment](https://github.com/nix-community/lanzaboote/blob/v1.2.0/docs/how-to-guides/enable-measured-boot.md) if the command prints `true`. Otherwise **keep passphrase unlock** and inspect `journalctl -b -u systemd-pcrlock-make-policy.service`.

A TPM without a PIN can support unattended restarts, but a stolen intact computer can still boot into the login screen. For an attended workstation, Lanzaboote recommends an additional PIN. Never store the unlock key on the EFI partition or in the Nix store.

## Access and credentials

- **Tailscale:** ordinary reboots preserve sign-in. If the [node key expires](https://tailscale.com/kb/1028/key-expiry) or the device loses its state, run `sudo tailscale up` and [check the machine name](#tailscale-machine-names). For a remote-only host, arrange another way in before expiry.
- **Claude token (annual):** run `NIXPKGS_ALLOW_UNFREE=1 nix run --impure --inputs-from . nixpkgs#claude-code -- setup-token`. Paste the result into the hidden prompt from `just secret-set claude-oauth-token`, then [publish the rotation](secrets.md#set-or-rotate-a-secret).
- **SSH and SOPS:** [rotate SSH keys](secrets.md#rotate-ssh-keys) when needed. For a lost device or admin key, follow [recovery](secrets.md#recovery).
- **Framework swapfile:** if recreated, [remeasure `resume_offset`](installation.md#framework-first-boot), rebuild and reboot. Repeat the [resume checks](post-install.md#framework) before hibernating.

### Tailscale machine names

Fleet SSH uses the host name. Compare `hostname -s` and `tailscale ip -4` with the [Machines page](https://login.tailscale.com/admin/machines). If a stale entry holds `minipc`, for example, the new device can get `minipc-1`.

Identify both devices by IP before changing anything. [Rename](https://tailscale.com/docs/concepts/machine-names) the stale entry first, then explicitly rename the new device to `minipc`. The suffix doesn’t disappear automatically. From another workstation, check that `tailscale ping minipc` reaches the expected IP before running `just switch-all`.
