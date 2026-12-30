{ config, ... }:
{
  hosts.work-macbook = {
    system = "aarch64-darwin";
    description = "MacBook for work projects and day-to-day development.";
    login = "chenxin-yan";
    sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFrj7Yn9lgp1XFiyasJrIp07vjUGPcm2HX+/IN+JRTXI";
    hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJW8vNTWNJVEcWtJ/qbTNVJYemgy6KCD9F9vmomdxsCa";

    features = with config.features; [
      workstation
      desktop
    ];

    # Docker via colima instead of podman (see homeManager below).
    exclude = with config.features; [ podman ];

    darwin =
      { host, ... }:
      {
        system.stateVersion = 6;

        # TODO: Remove when nixpkgs fixes the extra IOSurfaceRef pointer
        # in gfxstream, which blocks Colima on Darwin.
        # https://github.com/NixOS/nixpkgs/pull/607718
        nixpkgs.overlays = [
          (_: prev: {
            gfxstream = prev.gfxstream.overrideAttrs (old: {
              postPatch = old.postPatch + ''
                substituteInPlace host/gl/glestranslator/EGL/MacNative.m \
                  --replace-fail 'IOSurfaceRef* surface = (IOSurfaceRef*)iosurface;' 'IOSurfaceRef surface = (IOSurfaceRef)iosurface;'
              '';
            });
          })
        ];

        users.users.${host.login} = {
          home = "/Users/${host.login}";
          uid = 501;
        };
      };

    homeManager =
      { pkgs, ... }:
      {
        home.stateVersion = "25.05";

        home.packages = with pkgs; [
          colima
          docker
          docker-compose
          docker-buildx
        ];

        programs.lazydocker.enable = true;
      };
  };
}
