# Raspberry Pi 5 on its NVMe, migrated from Debian (cyanpi) in 2026-10.
# Installed by flashing system.build.sdImage, so the sd-image module stays:
# it owns the disk layout and grows / on first boot.
{ inputs, config, ... }:
{
  # Board support. Keeps its own nixpkgs: the board module takes the kernel
  # and firmware from it, which nixos-raspberrypi.cachix.org has prebuilt.
  # Its README recommends main as the stable branch.
  flake-file.inputs.nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";

  hosts.pi = {
    system = "aarch64-linux";
    login = "cyan";
    sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEA9KJWsS/AqxAP1FJ86E4OkiYszggB7mKtyoMxqE5Th";

    features = with config.features; [
      server
      secrets
      hermes
      dokploy
      agents
    ];

    nixos =
      {
        config,
        host,
        lib,
        modulesPath,
        pkgs,
        ...
      }:
      {
        # Its board modules take the flake as a module argument.
        _module.args.nixos-raspberrypi = inputs.nixos-raspberrypi;
        imports = with inputs.nixos-raspberrypi.nixosModules; [
          inputs.nixos-raspberrypi.lib.inject-overlays
          trusted-nix-caches
          raspberry-pi-5.base
          sd-image
        ];
        # The image module pulls in the installer's tool set (and ZFS, built
        # against the vendor kernel); this is a server, not install media.
        disabledModules = [ (modulesPath + "/profiles/base.nix") ];
        # The image module also turns on drivers for every board and disk
        # type; the board module already brings the Pi 5's (NVMe, PCIe,
        # USB). Fewer modules keep each generation's initrd small on the
        # firmware partition.
        hardware.enableAllHardware = lib.mkForce false;
        # TODO: remove this workaround once nixos-raspberrypi fixes
        # https://github.com/nvmd/nixos-raspberrypi/issues/201:
        # its kernel is built by its own nixpkgs 26.05, so it lacks the
        # buildDTBs and target attributes that 26.11 modules read. Adding
        # them to passthru keeps the derivation, so the kernel still comes
        # prebuilt from nixos-raspberrypi.cachix.org.
        boot.kernelPackages = pkgs.linuxPackagesFor (
          inputs.nixos-raspberrypi.packages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_rpi5.kernel.overrideAttrs
            (prev: {
              passthru = prev.passthru // {
                buildDTBs = true;
                target = "Image";
              };
            })
        );

        # Its colours come from a palette built at evaluation, which an x86_64
        # machine can't build for aarch64, so `nix flake check` would fail
        # there. Headless, so the console is rarely seen anyway.
        catppuccin.tty.enable = false;

        time.timeZone = "America/Los_Angeles";

        sops.secrets.cyan-password = {
          sopsFile = ../../../secrets/hosts/pi.yaml;
          neededForUsers = true;
        };
        users.users.${host.login} = {
          isNormalUser = true;
          description = "Chenxin Yan";
          # Matches the owner of the restored home files.
          uid = 1000;
          extraGroups = [ "wheel" ];
          hashedPasswordFile = config.sops.secrets.cyan-password.path;
          linger = true; # user services (Hermes, Atlas sync) run without a login
        };

        environment.systemPackages = [ pkgs.git ];

        # Everything but SSH stays on the tailnet; SSH also on the LAN as a
        # way in when Tailscale is down (services.openssh opens port 22).
        networking.firewall.trustedInterfaces = [ "tailscale0" ];
        services.tailscale.openFirewall = true;

        # Let Tailscale (MagicDNS) manage DNS through resolved rather than
        # rewriting resolv.conf: https://github.com/tailscale/tailscale/issues/4254
        services.resolved.enable = true;
        # TODO: remove once https://github.com/NixOS/nixpkgs/issues/569970 is
        # fixed (fix PR: https://github.com/NixOS/nixpkgs/pull/569997): dhcpcd hands the router's DNS servers to resolved through a
        # polkit rule (nixpkgs#370971) but doesn't turn polkit on; without it
        # resolved has no upstream servers, and Docker containers can't
        # resolve names.
        security.polkit.enable = true;

        system.stateVersion = "26.11";
      };

    homeManager = {
      home.stateVersion = "26.11";
    };
  };
}
