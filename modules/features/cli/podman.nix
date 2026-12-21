# Podman: the NixOS service on Linux; on macOS Home Manager runs the
# podman machine. Client tooling comes from the Home Manager half on both.
{
  features.podman.nixos =
    { host, ... }:
    {
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
        dockerSocket.enable = true;
        defaultNetwork.settings.dns_enabled = true;
      };

      users.users.${host.login}.extraGroups = [ "podman" ];
    };

  features.podman.homeManager =
    { pkgs, lib, ... }:
    let
      isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
    in
    {
      home.packages = with pkgs; [
        docker-compose
        dive

        # editor
        dockerfile-language-server
        docker-compose-language-service
        hadolint
      ];

      services.podman = lib.mkIf isDarwin {
        enable = true;
      };

      programs.lazydocker = {
        enable = true;
        settings.commandTemplates.dockerCompose = "docker-compose";
      };

      programs.zsh = {
        shellAliases = {
          dk = "lazydocker";
        }
        // lib.optionalAttrs isDarwin {
          docker = "podman";
        };

        # Podman derives the default machine's API socket from TMPDIR on Darwin.
        # Match that path without launching `podman machine inspect` in every shell.
        initContent = lib.mkIf isDarwin ''
          export DOCKER_HOST="unix://''${''${TMPDIR:-/tmp}%/}/podman/podman-machine-default-api.sock"
        '';
      };
    };
}
