{ config, inputs, ... }:
{
  flake-file.inputs = {
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Secure Boot; pinned to a release, as upstream advises.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  hosts.framework = {
    system = "x86_64-linux";
    description = "Personal Linux laptop for development and desktop use.";
    login = "cyan";
    sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMtENOoPD6tqhI8inPtsB32iEscu6SF/UmYA840DYRX2";
    hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB9QRSkoFawCBrPaG9FE9R3ZXGi0FIRotcVM7GXIbWkH";

    features = with config.features; [
      workstation
      disko
      desktop
      home-wifi
    ];

    nixos =
      {
        config,
        host,
        lib,
        pkgs,
        ...
      }:
      {
        imports = [
          ./_hardware-configuration.nix
          ./_disko.nix
          inputs.nixos-hardware.nixosModules.framework-amd-ai-300-series
          inputs.lanzaboote.nixosModules.lanzaboote
        ];

        # Secure Boot with our own keys: lanzaboote signs every boot entry.
        # Keys are generated on first boot into /var/lib/sbctl (on the
        # encrypted root) and written to the firmware by systemd-boot once the
        # BIOS is put in setup mode. Microsoft's and Framework's built-in keys
        # are kept: option ROMs and Framework's firmware updates need them.
        boot.lanzaboote = {
          enable = true;
          pkiBundle = "/var/lib/sbctl";
          # systemd-pcrlock, behind measured boot, allows at most 4.
          configurationLimit = 4;
          autoGenerateKeys.enable = true;
          autoEnrollKeys = {
            enable = true;
            includeFirmwareBuiltinKeys = true;
          };
          # The TPM releases the disk key only when firmware (PCR 0), the
          # signed boot chain (4) and the Secure Boot state (7) match; every
          # rebuild and boot updates the policy. Lanzaboote calls PCRs 1-3
          # flaky. No TPM PIN, so the greeter is the only password. After a
          # BIOS update the TPM refuses once: unlock with the LUKS passphrase
          # in 1Password, and that boot re-seals for the new firmware. Only
          # re-enroll if pcrlock.json is deleted:
          #   systemd-cryptenroll --wipe-slot=tpm2 --tpm2-device=auto \
          #     --tpm2-pcrlock=/var/lib/systemd/pcrlock.json \
          #     --tpm2-pcrs=15:sha256=0000000000000000000000000000000000000000000000000000000000000000 \
          #     /dev/nvme0n1p2
          # (PCR 15 at zero: see _disko.nix.)
          measuredBoot = {
            enable = true;
            pcrs = [
              0
              4
              7
            ];
          };
        };
        environment.systemPackages = [ pkgs.sbctl ];
        boot.loader.efi.canTouchEfiVariables = true;
        # Skip the boot menu; hold Space at power-on to show it (older
        # generations, firmware setup).
        boot.loader.timeout = 0;

        # BAT1 only supports an end threshold. Set the cap, but let UPower
        # remember the toggle in Noctalia's Control Center → Power.
        services.udev.extraHwdb = ''
          battery:BAT1:*:dmi:*
           CHARGE_LIMIT=_,80
        '';

        # With no HibernateDelaySec, systemd hibernates only when the battery
        # runs low; Noctalia's suspend uses the same mode (noctalia/config).
        services.logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
        # Docked with the lid shut, the fingerprint reader in the power button
        # is out of reach, yet pam_fprintd waits for it before sudo and polkit
        # fall back to the password. Skip it while the lid is closed.
        # `rules` is experimental (hidden in nixpkgs' pam.nix, may change
        # without notice): recheck this after nixpkgs bumps.
        # TODO: drop once this fprintd MR is merged and released in nixpkgs:
        # https://gitlab.freedesktop.org/libfprint/fprintd/-/merge_requests/256
        security.pam.services = lib.genAttrs [ "sudo" "polkit-1" ] (name: {
          rules.auth.fprintd-skip-lid-closed = {
            order = config.security.pam.services.${name}.rules.auth.fprintd.order - 1;
            # On success, skip the one module after this: pam_fprintd.
            control = "[success=1 default=ignore]";
            modulePath = "${config.security.pam.package}/lib/security/pam_exec.so";
            args = [
              "quiet"
              "quiet_log"
              (toString (
                pkgs.writeShellScript "lid-closed" "${lib.getExe pkgs.gnugrep} -q closed /proc/acpi/button/lid/*/state"
              ))
            ];
          };
        });
        # The default "platform" mode enters ACPI S4 after writing the image; a
        # spurious wakeup event there makes the kernel roll back, and amdgpu
        # doesn't survive the rollback (black screen, niri crashes). Plain
        # power-off skips that check; nothing needs to wake the laptop from S4.
        systemd.sleep.settings.Sleep.HibernateMode = "shutdown";

        # The internal display stutters after resume with VRR, and amdgpu
        # times out changing Panel Replay state. Keep VRR and disable Replay.
        # TODO: remove once resume is smooth with Replay enabled on this panel.
        # https://gitlab.freedesktop.org/drm/amd/-/work_items/6225
        hardware.amdgpu.dcDebugMask.disableReplay = true;

        # Ryzen AI 300 support keeps improving upstream; Framework recommends the latest kernel.
        boot.kernelPackages = pkgs.linuxPackages_latest;

        time.timeZone = "America/Los_Angeles";

        users.users.${host.login} = {
          isNormalUser = true;
          description = "Chenxin Yan";
          uid = 1000;
          extraGroups = [
            "networkmanager"
            "wheel"
          ];
        };

        # The default system service re-runs Home Manager only when its
        # generation changes, so a switch that changes nothing skipped steps
        # that sync app-owned state (Helium's Preferences). As a user service,
        # Home Manager restarts it on every switch, like nix-darwin's
        # activation. Headless hosts keep the default, which activates before
        # logins at boot. Drop once the default mode re-runs on every switch:
        # https://github.com/nix-community/home-manager/issues/10030
        home-manager.startAsUserService = true;

        # The NixOS release this machine was installed with; read the release notes before changing.
        system.stateVersion = "26.05";
      };

    homeManager = {
      home.stateVersion = "26.11";
      programs.t3code.clientSettings = {
        diffLayout = "stacked";
        environmentIdentificationMode = "artwork";
      };
    };
  };
}
