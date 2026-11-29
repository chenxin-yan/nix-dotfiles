{ inputs, ... }:
{
  flake-file.inputs = {
    yazi-omp = {
      url = "github:saumyajyoti/omp.yazi";
      flake = false;
    };
    yazi-system-clipboard = {
      url = "github:orhnk/system-clipboard.yazi";
      flake = false;
    };
    # nixpkgs' yaziPlugins.compress (tag 0.6) calls fs.unique_name, which
    # yazi 26.x removed. Switch to it once nixpkgs packages a newer rev:
    # https://github.com/KKV9/compress.yazi/issues/39
    yazi-compress = {
      url = "github:KKV9/compress.yazi";
      flake = false;
    };
  };

  features.yazi.homeManager =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    {
      home.file = {
        ".config/yazi/yazi.toml".source = ./config/yazi.toml;
        ".config/yazi/keymap.toml".source = ./config/keymap.toml;
      };

      # cb backs the system-clipboard plugin (<C-y>), which copies files for
      # GUI apps to paste, so headless machines skip it; there the plugin just
      # reports the failure. Every Mac has a desktop.
      home.packages = lib.optional (
        pkgs.stdenv.hostPlatform.isDarwin || osConfig.services.graphical-desktop.enable
      ) pkgs.clipboard-jh;

      programs.yazi = {
        enable = true;
        shellWrapperName = "y";
        plugins = {
          inherit (pkgs.yaziPlugins)
            full-border
            no-status
            vcs-files
            chmod
            git
            ;
          omp = inputs.yazi-omp;
          system-clipboard = inputs.yazi-system-clipboard;
          compress = inputs.yazi-compress;
        };

        initLua = ''
          require("git"):setup()
          require("full-border"):setup()
          require("no-status"):setup()
          require("omp"):setup({ config = "${config.xdg.configHome}/oh-my-posh/config.json" })
        '';
      };

      programs.zsh.initContent = ''
        yazi-widget() {
          zle -I  # Prepare the terminal for external command
          y < $TTY  # Home Manager's wrapper: cd to where yazi was left
          for precmd_func in $precmd_functions; do
            $precmd_func
          done
          zle reset-prompt
        }
        zle -N yazi-widget
        bindkey '^e' yazi-widget
      '';
    };
}
