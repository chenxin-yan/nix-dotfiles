{ config, ... }:
{
  # SSH workstations publish themes too, without installing the desktop app
  # or starting a second server alongside the one launched by T3 over SSH.
  features.t3code.homeManager =
    { config, lib, ... }:
    let
      inherit (config.catppuccin) sources flavor accent;
      palette = (lib.importJSON "${sources.palette.src}/palette.json").${flavor};
      hex = lib.mapAttrs (_: color: color.hex) palette.colors;
      accentHex = hex.${accent};
      tint = color: "${color}1a"; # 10% opacity for status backgrounds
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
          canvas = hex.base;
          accent = accentHex;
          # Without role overrides T3 synthesizes its own palette from canvas and accent.
          colors = {
            inherit (hex) text;
            textMuted = hex.subtext0;
            mutedForeground = hex.subtext0;
            secondaryLabel = hex.subtext1;
            iconMuted = hex.subtext0;
            placeholder = hex.subtext0;
            surface = hex.mantle;
            surfaceRaised = hex.mantle;
            surfaceOverlay = hex.base;
            border = hex.surface0;
            input = hex.surface1;
            muted = hex.surface0;
            secondary = hex.surface0;
            secondaryForeground = hex.text;
            accentForeground = hex.crust;
            accentSurface = hex.surface0;
            accentSurfaceForeground = hex.text;

            toolbarForeground = hex.text;
            toolbarBorder = hex.surface0;
            toolbarControl = hex.mantle;
            toolbarControlForeground = hex.text;
            toolbarControlHover = hex.surface0;
            sidebar = hex.mantle;
            sidebarForeground = hex.text;
            sidebarMutedForeground = hex.subtext1;
            sidebarControlSurface = hex.base;
            sidebarRowHover = hex.base;
            sidebarRowActive = hex.surface1;
            sidebarRowSelected = hex.surface0;
            sidebarBorder = hex.crust;

            messageSurface = hex.surface0;
            messageForeground = hex.text;
            messageAction = accentHex;
            messageActionForeground = hex.crust;
            messageActionHover = hex.blue;
            codeBackground = hex.mantle;
            codeForeground = hex.text;

            error = hex.red;
            errorForeground = hex.red;
            errorSurface = tint hex.red;
            warning = hex.yellow;
            warningForeground = hex.yellow;
            warningSurface = tint hex.yellow;
            update = accentHex;
            updateForeground = accentHex;
            updateSurface = tint accentHex;
            searchMatchBackground = hex.yellow;
            searchMatchForeground = hex.crust;
            searchMatchActiveBackground = hex.peach;
            searchMatchActiveForeground = hex.crust;

            terminalForeground = hex.text;
            terminalSelection = hex.surface1;
            terminalScrollbar = hex.surface1;
            terminalScrollbarHover = hex.surface2;
          };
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
