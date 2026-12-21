# Reads config.dotfiles, hence the paths include.
{ config, ... }:
{
  features.zsh.includes = with config.features; [ paths ];

  features.zsh.darwin =
    { host, pkgs, ... }:
    {
      programs.zsh.enable = true;
      # Home Manager runs compinit with its larger fpath; a second run from
      # /etc/zshrc rebuilds the completion dump on every shell start (~1.3 s).
      programs.zsh.enableGlobalCompInit = false;
      users.users.${host.login}.shell = pkgs.zsh;
    };
  features.zsh.nixos =
    { host, pkgs, ... }:
    {
      programs.zsh.enable = true;
      programs.zsh.enableGlobalCompInit = false; # as on darwin
      users.users.${host.login}.shell = pkgs.zsh;
    };

  features.zsh.homeManager =
    { config, ... }:
    {
      imports = [
        ./_scripting.nix
      ];

      home.shell.enableZshIntegration = true;

      # Colorize man pages with bat
      home.sessionVariables = {
        MANPAGER = "sh -c 'col -bx | bat -l man -p'";
        MANROFFOPT = "-c";
      };

      programs.zsh = {
        enable = true;
        defaultKeymap = "viins";
        dotDir = "${config.xdg.configHome}/zsh";
        # macOS and Nix Zsh otherwise rebuild each other's completion dump.
        completionInit = ''autoload -U compinit && compinit -d "$ZDOTDIR/.zcompdump-$ZSH_VERSION"'';
        history = {
          size = 100000;
          path = "${config.xdg.dataHome}/zsh/history";
          ignoreAllDups = true;
          expireDuplicatesFirst = true;
          extended = true;
        };
        setOptions = [ "HIST_REDUCE_BLANKS" ];
        autosuggestion.enable = true;
        syntaxHighlighting.enable = true;
        initContent = ''
          zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
          zstyle ':completion:*' list-colors "''${(s.:.)LS_COLORS}"
          zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'

          # Shell behavior
          setopt auto_cd            # type a bare dir name to cd into it
          setopt numeric_glob_sort  # sort globs numerically (f1 f2 f10, not f1 f10 f2)
          setopt no_beep            # silence the terminal bell

          # Vi mode keybindings
          bindkey -M vicmd 'H' beginning-of-line
          bindkey -M vicmd 'L' end-of-line
          bindkey '^p' history-search-backward
          bindkey '^n' history-search-forward
          bindkey '^y' autosuggest-accept

          # Remap fzf cd widget from Alt+C to Alt+D
          bindkey -M viins -r '\ec'  # Remove default Alt+C binding from insert mode
          bindkey -M vicmd -r '\ec'  # Remove default Alt+C binding from command mode
          bindkey -M viins '\ed' fzf-cd-widget  # Bind to Alt+D in insert mode
          bindkey -M vicmd '\ed' fzf-cd-widget  # Bind to Alt+D in command mode

          # Double ESC to prepend sudo to last command
          sudo-command-line() {
            if [[ -z $BUFFER ]]; then
              BUFFER="sudo $(fc -ln -1)"
            else
              BUFFER="sudo $BUFFER"
            fi
            zle end-of-line
          }
          zle -N sudo-command-line
          bindkey '\e\e' sudo-command-line

          # FZF custom completion functions
          # Use fd for path completion
          _fzf_compgen_path() {
            fd --hidden --exclude .git . "$1"
          }

          # Use fd for directory completion
          _fzf_compgen_dir() {
            fd --type=d --hidden --exclude .git . "$1"
          }

          # Advanced customization of fzf options via _fzf_comprun function
          _fzf_comprun() {
            local command=$1
            shift
            
            case "$command" in
              cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
              export|unset) fzf --preview "eval 'echo \''$'{}" "$@" ;;
              ssh)          fzf --preview 'dig {}'                   "$@" ;;
              *)            fzf --preview 'if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi' "$@" ;;
            esac
          }
        '';
        shellAliases = {
          # File operations
          ls = "eza --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions";
          ll = "eza -ah --color=always --long --git --no-filesize --icons=always --no-time --no-user --no-permissions";
          tree = "eza -TL 3 --color=always --icons=always --git";
          cat = "bat";

          c = "clear";
        };
      };

      programs.direnv = {
        enable = true;
        silent = true;
        nix-direnv.enable = true;
      };

      programs.eza = {
        enable = true;
      };

      programs.ripgrep.enable = true;

      programs.fd.enable = true;

      programs.bat = {
        enable = true;
      }; # better cat

      programs.zoxide = {
        enable = true;
        options = [ "--cmd cd" ];
      }; # better cd

      programs.fzf = {
        enable = true;

        defaultCommand = "fd --hidden --strip-cwd-prefix --exclude .git";
        fileWidget = {
          command = "fd --hidden --strip-cwd-prefix --exclude .git";
          options = [
            "--preview 'if [ -d {} ]; then eza --tree --color=always {} | head -200; else bat -n --color=always --line-range :500 {}; fi'"
          ];
        };

        changeDirWidget = {
          command = "fd --type=d --hidden --strip-cwd-prefix --exclude .git";
          options = [
            "--preview 'eza --tree --color=always {} | head -200'"
          ];
        };
      };

      programs.oh-my-posh = {
        enable = true;
        settings = {
          version = 4;
          final_space = true;

          palette = {
            closer = "p:os";
            lavender = "#B4BEFE";
            os = "#ACB0BE";
            pink = "#F5C2E7";
            yellow = "#f9e2af";
            green = "#a6e3a1";
          };

          secondary_prompt = {
            template = " ";
            foreground = "p:closer";
          };

          transient_prompt = {
            template = " ";
            foreground_templates = [
              "{{if gt .Code 0}}p:pink{{end}}"
              "{{if eq .Code 0}}p:closer{{end}}"
            ];
          };

          blocks = [
            {
              type = "prompt";
              alignment = "left";
              newline = true;
              segments = [
                {
                  template = "{{ .Path }} ";
                  foreground = "p:pink";
                  type = "path";
                  style = "plain";
                  options = {
                    folder_icon = "....";
                    style = "agnoster_short";
                  };
                }
                {
                  template = "{{ .HEAD }} ";
                  foreground = "p:lavender";
                  type = "git";
                  style = "plain";
                  options = {
                    branch_icon = " ";
                    cherry_pick_icon = " ";
                    commit_icon = " ";
                    merge_icon = " ";
                    no_commits_icon = " ";
                    rebase_icon = " ";
                    revert_icon = " ";
                    tag_icon = " ";
                  };
                }
              ];
            }
            {
              type = "rprompt";
              overflow = "hidden";
              segments = [
                {
                  type = "project";
                  template = " {{ if .Error }}{{ .Error }}{{ else }}{{ if .Version }} {{.Version}}{{ end }} {{ if .Name }}{{ .Name }}{{ end }}{{ end }} ";
                  foreground = "p:green";
                  style = "plain";
                }
                {
                  template = "{{ .FormattedMs }}";
                  foreground = "p:yellow";
                  type = "executiontime";
                  style = "plain";
                }
              ];
            }
            {
              type = "prompt";
              alignment = "left";
              newline = true;
              segments = [
                {
                  template = "";
                  type = "text";
                  style = "plain";
                  foreground_templates = [
                    "{{if gt .Code 0}}p:pink{{end}}"
                    "{{if eq .Code 0}}p:closer{{end}}"
                  ];
                }
              ];
            }
          ];
        };
      };

    };
}
