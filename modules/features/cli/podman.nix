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

      # TODO: drop once https://github.com/NixOS/nixpkgs/issues/594855 is fixed;
      # language-docker and spdx have upper bounds that exclude GHC 9.12 boot packages.
      hadolint =
        with pkgs.haskell.lib.compose;
        justStaticExecutables
          (pkgs.haskellPackages.extend (
            _: super: {
              language-docker = doJailbreak super.language-docker;
              spdx = doJailbreak super.spdx;
            }
          )).hadolint;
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

        initContent = lib.mkIf isDarwin (
          lib.mkAfter ''
            # Set DOCKER_HOST for Podman machine on macOS.
            if command -v podman >/dev/null 2>&1; then
              export DOCKER_HOST=unix://$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')
            fi
          ''
        );
      };
    };
}
