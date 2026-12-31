{ config, ... }:
{
  # SSH workstations publish themes too, without installing the desktop app
  # or starting a second server alongside the one launched by T3 over SSH.
  features.t3code.homeManager =
    { config, lib, ... }:
    let
      inherit (config.catppuccin) sources flavor accent;
      palette = (lib.importJSON "${sources.palette.src}/palette.json").${flavor};
      theme = "catppuccin-${flavor}-${accent}";
    in
    {
      programs.t3code = {
        enable = true;
        package = lib.mkDefault null;
        # T3 adopts a published default once, then respects the client's choice.
        userSettings.defaultTheme = theme;
        themes.${theme} = {
          name = "Catppuccin ${palette.name} ${palette.colors.${accent}.name}";
          appearance = if palette.dark then "dark" else "light";
          canvas = palette.colors.base.hex;
          accent = palette.colors.${accent}.hex;
        };
      };
    };

  features.t3code-desktop = {
    includes = [ config.features.t3code ];
    # Keep the native updater on macOS; Linux updates with nixpkgs.
    darwin.homebrew.casks = [ "t3-code" ];

    homeManager =
      { lib, pkgs, ... }:
      lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        programs.t3code.package = pkgs.t3code;

        # Electron registers its own executable without the T3 app argument.
        xdg.desktopEntries.t3code-url-handler = {
          name = "T3 Code URL Handler";
          exec = "t3code-desktop %u";
          noDisplay = true;
          mimeType = [ "x-scheme-handler/t3code" ];
        };
        xdg.mimeApps.defaultApplications."x-scheme-handler/t3code" = "t3code-url-handler.desktop";
      };
  };
}
