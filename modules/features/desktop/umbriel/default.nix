{ config, ... }:
{
  features.umbriel = {
    includes = with config.features; [ paths ];

    # Registers the session with the greeter and installs its portal.
    nixos.programs.umbriel.enable = true;

    homeManager =
      { config, ... }:
      {
        xdg.configFile."umbriel/config.toml".source =
          config.lib.file.mkOutOfStoreSymlink "${config.dotfiles}/modules/features/desktop/umbriel/config.toml";
      };
  };
}
