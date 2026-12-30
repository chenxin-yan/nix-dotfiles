{
  features.git.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      identity = {
        name = "Chenxin Yan";
        email = "yanchenxin2004@gmail.com";
      };
    in
    {
      home.packages = [ pkgs.hunk ];

      xdg.configFile."hunk/config.toml".text = ''
        theme = "catppuccin-mocha"
      '';

      programs.git = {
        enable = true;

        settings = {
          user = identity;
          url."https://github.com/".insteadOf = lib.mkIf (!config.programs.gh.enable) [
            "git@github.com:"
            "ssh://git@github.com/"
          ];

          alias = {
            co = "checkout";
            br = "branch";
            st = "status -sb";
            lg = "log --oneline --graph --decorate";
            amend = "commit --amend --no-edit";
          };

          init.defaultBranch = "main";
          pull.rebase = true;
          rebase.autosquash = true;
          push.default = "current";
          fetch.prune = true;
          core.editor = "nvim";
          core.pager = "hunk pager";
          difftool.prompt = false;
        };
      };

      programs.difftastic = {
        enable = true;
        git = {
          enable = true;
          mode = "difftool";
        };
      };

      # Hunk's bundled review skill belongs with the Hunk/Git module so it is
      # installed only when the tool it documents is enabled.
      home.file.".agents/skills/hunk-review" = {
        source = "${pkgs.hunk}/share/skills/hunk/hunk-review";
        recursive = true;
      };

      programs.lazygit = {
        enable = true;
        settings = {
          git.diffRenderers = [
            {
              type = "stdinFilter";
              command = "hunk pager --mode {{if ge .width 160}}split{{else}}unified{{end}}";
              colorArg = "never";
            }
            {
              type = "extDiff";
              command = "difft --color=always";
            }
            {
              type = "rawGit";
              colorArg = "always";
            }
          ];
          keybinding = {
            universal = {
              quit = [
                "Q"
                "<ctrl+c>"
              ];
              quitWithoutChangingDirectory = "q";
            };
          };
        };
      };

      programs.zsh = {
        shellAliases = {
          g = "git";

          di = "hunk diff";
          dib = "hunk diff origin/HEAD...HEAD";
          dil = "hunk show";
          diw = "hunk diff --watch";
        };
      };

      programs.zsh.initContent = ''
        lazygit-widget() {
          lg
          for precmd_func in $precmd_functions; do
            $precmd_func
          done
          zle reset-prompt
        }
        zle -N lazygit-widget
        bindkey '^g' lazygit-widget
      '';
    };
}
