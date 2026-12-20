# Maintenance

Run repo commands from `~/dotfiles`. For first-time sign-ins and permissions, use the [post-install checklist](post-install.md).

## Nix updates

- Run `just update [input…]` to regenerate `flake.nix` and update the lockfile. Review the diff and test with `just switch` before publishing.
- From a workstation, `just switch-all` builds one `origin/main` revision across the fleet, then activates successful builds one at a time. It skips unreachable hosts and reports other failures. Each checkout must be on clean `main` and able to fast-forward.
- **Servers** with `auto-upgrade` rebuild from `main` at 04:40. `pi` uses this timer. `minipc` excludes it until unattended unlock is verified. To trigger an enabled upgrade, run `sudo systemctl start nixos-upgrade`. Check `journalctl -u nixos-upgrade.service` if it fails.
- Run `just clean` to collect old generations and optimize the store. Keep a known-good generation until you've verified the new one.

## Unlock minipc over Ethernet

If the disk is locked, normal SSH and Tailscale are not available. From the personal Mac on the same LAN, use the wired DHCP address and the [pinned initrd key](installation.md#minipc-lan-unlock):

```sh
ssh -tt -F /dev/null -p 2222 -i ~/.ssh/id_ed25519 -o IdentitiesOnly=yes -o IdentityAgent=none \
  -o HostKeyAlias=minipc-unlock -o UserKnownHostsFile=~/.ssh/minipc-unlock.known_hosts \
  -o GlobalKnownHostsFile=/dev/null -o StrictHostKeyChecking=yes root@LAN_IP
```

Replace `LAN_IP` with the current address. Stop on a host key mismatch. The only command allowed is the disk passphrase prompt. If the prompt isn't ready, reconnect. After unlock, the session closes and normal SSH returns on port 22. Before rotating the Mac's login key, make sure you can rebuild the initrd with the replacement and have console access.

## Outside Nix

| Where | What to update |
| --- | --- |
| Macs | Use _System Settings → Software Update_ for macOS and firmware. Run `brew update && brew upgrade` for Homebrew. |
| Workstations | Run `pi update --extensions` for unpinned npm extensions. |
| Framework | Have the LUKS passphrase from 1Password ready **before** `fwupdmgr refresh && fwupdmgr update`. Expect a passphrase prompt on the next boot while the TPM policy updates. Verify automatic unlock on the following boot. Hold Space at power-on for the boot menu or BIOS. |
| Mini PC (GEEKOM A6) | Download the BIOS for the exact model from GEEKOM support and follow the vendor's flashing instructions. |
| Raspberry Pi 5 | Run `nix shell --inputs-from . nixpkgs#raspberrypi-eeprom -c sudo rpi-eeprom-update -a`, then reboot. |

## Access and credentials

- **Tailscale:** ordinary reboots preserve sign-in. If the [node key expires](https://tailscale.com/kb/1028/key-expiry) or the device loses its state, run `sudo tailscale up` and [check the machine name](#tailscale-machine-names). For a remote-only host, arrange another way in before expiry.
- **Claude token (annual):** run `NIXPKGS_ALLOW_UNFREE=1 nix run --impure --inputs-from . nixpkgs#claude-code -- setup-token`. Paste the result into the hidden prompt from `just secret-set claude-oauth-token`, then [publish the rotation](secrets.md#set-or-rotate-a-secret).
- **SSH and SOPS:** [rotate SSH keys](secrets.md#rotate-ssh-keys) when needed. For a lost device or admin key, follow [recovery](secrets.md#recovery).
- **Framework swapfile:** if recreated, [remeasure `resume_offset`](installation.md#hibernation), rebuild and reboot. Repeat the [resume checks](post-install.md#framework) before hibernating.

### Tailscale machine names

Fleet SSH uses the host name. Compare `hostname -s` and `tailscale ip -4` with the [Machines page](https://login.tailscale.com/admin/machines). If a stale entry holds `minipc`, for example, the new device can get `minipc-1`.

Identify both devices by IP before changing anything. [Rename](https://tailscale.com/docs/concepts/machine-names) the stale entry first, then explicitly rename the new device to `minipc`. The suffix doesn’t disappear automatically. From another workstation, check that `tailscale ping minipc` reaches the expected IP before running `just switch-all`.
