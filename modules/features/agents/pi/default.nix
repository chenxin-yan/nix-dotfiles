{ inputs, config, ... }:
let
  # Owned by the login: pi runs as the user.
  declareSecret =
    { host, ... }:
    {
      sops.secrets.firecrawl.owner = host.login;
      sops.secrets.gemini-api-key.owner = host.login;
      sops.secrets.slack-mcp-user-token.owner = host.login;
    };
in
{
  flake-file.inputs.pi-catppuccin = {
    url = "github:otahontas/pi-coding-agent-catppuccin";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  features.pi.includes = with config.features; [
    secrets
    wakatime
  ];
  features.pi.darwin = declareSecret;
  features.pi.nixos = declareSecret;

  features.pi.homeManager =
    {
      config,
      osConfig,
      pkgs,
      lib,
      ...
    }:
    let
      piNpm = pkgs.writeShellScriptBin "pi-npm" ''
        export PATH="${pkgs.nodejs}/bin:$PATH"
        exec ${pkgs.nodejs}/bin/npm "$@"
      '';

      models = import ../_models.nix;

      # Single source of truth for declarative pi npm packages. Names are
      # bare here; the `npm:` prefix is added for settings.json below.
      piPackages = [
        "pi-web-access"
        # WakaTime time tracking; see the wakatime feature.
        "pi-wakatime"
        # Todo list tracking with live overlay above the editor. Provides
        # the `todo` tool, `/todos` command, and `blockedBy` dependency
        # tracking with cycle detection.
        "@juicesharp/rpiv-todo"
        # Side conversation channel — /btw <question> opens a panel where a
        # tool-less clone of the primary model answers from a read-only
        # snapshot of the main transcript. Side answers never pollute the
        # main session.
        "@juicesharp/rpiv-btw"
        # Structured clarifying-question tool — `ask_user_question` presents
        # a tabbed dialog with single/multi-select questions, side-by-side
        # option previews, per-option notes, and a Submit-tab review step.
        "@juicesharp/rpiv-ask-user-question"
        # Background process manager — the `process` tool starts dev servers,
        # test watchers, builds, log tails and keeps the conversation going.
        # /ps panel, /ps:logs, logWatches for runtime stdout/stderr alerts.
        "@aliou/pi-processes"
        # Run interactive CLIs (vim, psql, ssh, dev servers, sub-agent CLIs)
        # in a TUI overlay with 4 modes: interactive, hands-free, dispatch,
        # monitor. Commands: /spawn, /attach, /dismiss. Ships an
        # `interactive-shell` skill auto-registered via pi.skills. Runtime
        # dep zigpty ships prebuilt PTY binaries (no node-gyp on install).
        "pi-interactive-shell"
        # Remote-control pi from Slack DMs over Socket Mode. /slk-bridge;
        # tokens live in ~/.pi/slk-bridge.json (written by the extension).
        "pi-slack-bridge"
      ]
      ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
        # Desktop app observation and control. The NixOS host is headless.
        "@injaneity/pi-computer-use"
      ];
    in
    {
      home.packages = with pkgs; [
        # Keep gcloud available for Application Default Credentials.
        google-cloud-sdk

        # The agents feature declares the secret. Pi prefers a credential in
        # its auth.json, so `/logout anthropic` once to use this one.
        ((import ../_claude-token.nix).wrap {
          inherit pkgs osConfig;
        } "ANTHROPIC_OAUTH_TOKEN" pi-coding-agent)
      ];

      # pi-web-access prefers this path when XDG_CONFIG_HOME is set. The key
      # is read from the sops secret at use, so it never enters the store.
      xdg.configFile."pi/web-search.json".text = builtins.toJSON {
        provider = "firecrawl";
        firecrawlBaseUrl = "https://api.firecrawl.dev";
        firecrawlApiKey = "!${pkgs.coreutils}/bin/cat ${lib.escapeShellArg osConfig.sops.secrets.firecrawl.path}";
      };

      # Seed global pi settings. Only values that diverge from upstream
      # defaults are listed; everything else is left to pi's defaults.
      #
      # `enabledModels` is the ordered cycle list used by Ctrl+P (and the
      # default model picker on launch). Patterns resolve via
      # `resolveModelScope`: provider-qualified IDs match exactly and are
      # preferred over globs because they avoid pulling in dated variants
      # (e.g. claude-sonnet-4-6-20250929) and unrelated families.
      #
      # Shared agent instructions and ~/.agents/skills live in the parent
      # agents feature; this module only keeps Pi runtime settings.
      #
      # settings.json is a read-only store symlink on purpose: Pi's own
      # writes (/settings, Ctrl+S in the model picker, `pi install/remove`,
      # changelog bookkeeping) don't persist. Change defaults here instead.
      home.file = {
        ".pi/agent/settings.json".text = builtins.toJSON {
          defaultProvider = "anthropic";
          defaultModel = models.opus.id;
          defaultThinkingLevel = "high";
          enabledModels = [
            "anthropic/${models.opus.id}"
            "openai-codex/${models.astra.id}"
          ];
          # Pi passes its managed ~/.pi/agent/npm install prefix explicitly;
          # this wrapper only supplies npm from the Nix-managed Node package.
          npmCommand = [ "${piNpm}/bin/pi-npm" ];
          # Pi installs missing entries into its managed npm directory and
          # loads extensions/skills/prompts/themes from each manifest. The
          # `npm:` prefix is required so parseSource() treats these as npm
          # packages rather than local paths.
          packages = map (p: "npm:${p}") piPackages;
          # Custom theme name (matches `name` field inside the JSON file).
          # Pi auto-discovers theme files from ~/.pi/agent/themes/.
          theme = "catppuccin-mocha";
          # Suppress the built-in logo + keybinding-hints block and the
          # "loaded resources" listing at session start
          # (interactive-mode.js startup header/details getters). The header
          # container itself is untouched, so the custom-header.ts extension below still renders
          # via setHeader. Net effect: a clean text-only startup header
          # without the wall of keybinding hints. `pi --verbose` overrides
          # this on demand; `/builtin-header` restores upstream header for
          # the current session.
          quietStartup = true;
          warnings.anthropicExtraUsage = false;
          # Default tree filter mode. "user-only" mirrors Ctrl+U so you
          # see only your own messages in /tree without having to toggle it
          # every time. Other options: "default", "no-tools", "labeled-only", "all".
          treeFilterMode = "user-only";
          # Disable install telemetry and provider attribution headers. Pi
          # otherwise sends a GET to https://pi.dev/api/report-install after
          # a version change (interactive-mode.js reportInstallTelemetry()).
          # We deliberately do NOT set PI_OFFLINE (it would also silence the
          # useful extension-update checks), so this explicit flag is what
          # actually suppresses the ping.
          enableInstallTelemetry = false;
        };

        # Catppuccin themes from upstream flake
        # (github:otahontas/pi-coding-agent-catppuccin). We consume the
        # package output directly and skip its Home Manager module, because
        # that module mutates settings.json via an activation hook which
        # conflicts with our declaratively-managed settings.json symlink.
        ".pi/agent/themes/catppuccin-mocha.json".source = "${
          inputs.pi-catppuccin.packages.${pkgs.stdenv.hostPlatform.system}.default
        }/share/pi/themes/catppuccin-mocha.json";

        # Override pi's default keybindings. Pi's history model is
        # branch-on-edit (no destructive undo); these bindings make the
        # branching workflow ergonomic with letter-mnemonic chords.
        # - app.session.resume: ctrl+b ("browse") opens the session picker
        #   without typing /resume. (Unbound upstream.)
        # - app.session.fork: ctrl+f ("fork") branches from the current
        #   point — the pi equivalent of "undo my last message". This
        #   shadows tui.editor.cursorRight's ctrl+f chord, but the right
        #   arrow still works for that.
        # - app.session.tree: ctrl+t ("tree") opens the session tree
        #   navigator. ctrl+t was app.thinking.toggle upstream — we move
        #   that to shift+ctrl+t (capital T = "manage Thinking") so we
        #   keep both behaviors.
        ".pi/agent/keybindings.json".text = builtins.toJSON {
          "app.session.resume" = "ctrl+b";
          "app.session.fork" = "ctrl+f";
          "app.session.tree" = "ctrl+t";
          "app.thinking.toggle" = "shift+ctrl+t";
        };

        ".pi/agent/extensions" = {
          source = ./extensions;
          recursive = true;
        };

        # Slack's MCP server acting as me, via the cyan-pi app's user token
        # (xoxp). The token is read at use, so it never enters the store.
        # Read-only like settings.json: /mcp exposure toggles don't persist.
        ".pi/agent/mcp.json".text = builtins.toJSON {
          mcpServers.slack = {
            url = "https://mcp.slack.com/mcp";
            headers.Authorization = "!echo Bearer $(${pkgs.coreutils}/bin/cat ${lib.escapeShellArg osConfig.sops.secrets.slack-mcp-user-token.path})";
          };
        };

        ".pi/agent/models.json".text = builtins.toJSON {
          providers.google.apiKey = "!${pkgs.coreutils}/bin/cat ${lib.escapeShellArg osConfig.sops.secrets.gemini-api-key.path}";

          # TODO: Remove these entries once https://pi.dev/models lists both Claude 5.6
          # models. Local entries replace rather than extend Pi's catalog metadata.
          providers.anthropic.models =
            let
              claude56 =
                model: cost:
                model
                // {
                  inherit cost;
                  input = [
                    "text"
                    "image"
                  ];
                  contextWindow = 1000000;
                  maxTokens = 128000;
                  reasoning = true;
                  thinkingLevelMap = {
                    off = null;
                    minimal = null;
                    xhigh = "xhigh";
                    max = "max";
                  };
                  compat = {
                    forceAdaptiveThinking = true;
                    supportsTemperature = false;
                    supportsMidConvoEffort = true;
                    supportsMidConvoSystemMessages = true;
                    supportsMidConvoToolChanges = true;
                    supportsStrictTools = true;
                  };
                };
            in
            [
              (claude56 models.sonnet {
                input = 2;
                output = 10;
                cacheRead = 0.1;
                cacheWrite = 2.5;
              })
              (claude56 models.opus {
                input = 4;
                output = 20;
                cacheRead = 0.2;
                cacheWrite = 5;
              })
            ];

          # Use the Codex maximum instead of Pi's 272K default.
          providers.openai-codex.modelOverrides.${models.astra.id}.contextWindow = 872000;
        };
      };

      programs.zsh.shellAliases = {
        p = "pi";
      };
    };
}
