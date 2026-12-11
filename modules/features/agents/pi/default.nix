{ inputs, config, ... }:
let
  # Owned by the login: pi runs as the user.
  declareSecret =
    { host, ... }:
    {
      sops.secrets.firecrawl.owner = host.login;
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

      inherit (inputs) ponytail;
      piWebAccessExtension = "${config.home.homeDirectory}/.pi/agent/npm/node_modules/pi-web-access/dist/index.js";
      ponytailExtension = "${ponytail}/pi-extension/index.js";

      # Single source of truth for declarative pi npm packages. Names are
      # bare here; the `npm:` prefix is added for settings.json below.
      piPackages = [
        # Builtin roles and orchestration; per-role routing lives below.
        "pi-subagents"
        # Direct messaging between independently running Pi sessions.
        "pi-intercom"
        # Required by upstream researcher/evidence-auditor tool contracts.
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
        # /fast toggles provider Fast mode (Codex `service_tier: priority`,
        # Claude `speed: fast` + beta) for the selected model.
        "@diegopetrucci/pi-fast"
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
        # The agents feature declares the secret. Pi prefers a credential in
        # its auth.json, so `/logout anthropic` once to use this one.
        ((import ../_claude-token.nix).wrap {
          inherit pkgs osConfig;
        } "ANTHROPIC_OAUTH_TOKEN" pi-coding-agent)
      ];

      home.sessionVariables = {
        PONYTAIL_QUIET_STARTUP = "1";
      };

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
          defaultProvider = "openai-codex";
          defaultModel = "gpt-6.3-astra";
          defaultThinkingLevel = "high";
          enabledModels = [
            "openai-codex/gpt-6.3-astra"
            "anthropic/claude-opus-5-5"
          ];
          # Pi passes its managed ~/.pi/agent/npm install prefix explicitly;
          # this wrapper only supplies npm from the Nix-managed Node package.
          npmCommand = [ "${piNpm}/bin/pi-npm" ];
          # Pi installs missing entries into its managed npm directory and
          # loads extensions/skills/prompts/themes from each manifest. The
          # `npm:` prefix is required so parseSource() treats these as npm
          # packages rather than local paths.
          #
          # Ponytail is a local package: its package.json `pi` manifest points
          # pi at the pinned store path, so the extension's relative
          # `../hooks` requires resolve in place (commands /ponytail*,
          # per-turn lazy-dev prompt). `skills = []` because the agents
          # feature already installs them into ~/.agents/skills; loading both
          # would trip pi's name-collision warning.
          packages = map (p: "npm:${p}") piPackages ++ [
            {
              source = "${ponytail}";
              skills = [ ];
            }
          ];
          # Children skip ~/.pi/agent/AGENTS.md unless asked; this gives every
          # role the same behavior rules as the parent session.
          subagents.defaultInheritGlobalContext = true;
          # Writers (worker, delegate) follow the parent model; critics
          # (reviewer, oracle) use the other family so a model never judges
          # its own family's work. Base overrides assume a Claude parent;
          # agentOverridesByProvider flips the critics to Opus when the parent
          # is Astra (Opus reviewer, Fable oracle). Haiku recon, Sonnet research audited by Astra.
          # Upstream returns provider failures; another model needs an explicit launch.
          #
          # Thinking stays high everywhere on purpose. Anthropic's effort guide
          # says Haiku 5.5 skips searches and stops early at low, and recommends
          # high for longer agent tasks on Haiku and Sonnet 5.5.
          #
          # Foreground children skip ambient extensions, so the two roles that
          # write code load ponytail explicitly; read-only roles go without.
          # Layers over agentOverrides below, keyed by the parent's provider.
          subagents.agentOverridesByProvider.openai-codex = {
            reviewer.model = "anthropic/claude-opus-5-5";
            # Fable 5.2: Anthropic's "Advisor" model, top on HLE/AA index;
            # oracle is rare and judgment-only, so its higher cost is worth it.
            oracle.model = "anthropic/claude-fable-5-2";
          };
          subagents.agentOverrides = {
            scout = {
              model = "anthropic/claude-haiku-5-5";
              thinking = "medium";
            };
            worker = {
              model = "inherit";
              thinking = "high";
              subagentOnlyExtensions = [ ponytailExtension ];
            };
            reviewer = {
              model = "openai-codex/gpt-6.3-astra";
              thinking = "high";
            };
            researcher = {
              model = "anthropic/claude-sonnet-5-5";
              thinking = "high";
              subagentOnlyExtensions = [ piWebAccessExtension ];
            };
            "evidence-auditor" = {
              model = "openai-codex/gpt-6.3-astra";
              thinking = "high";
              subagentOnlyExtensions = [ piWebAccessExtension ];
            };
            oracle = {
              model = "openai-codex/gpt-6.3-astra";
              thinking = "high";
            };
            delegate = {
              model = "inherit";
              thinking = "high";
              subagentOnlyExtensions = [ ponytailExtension ];
            };
          };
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

        # Custom startup header. Replaces pi's built-in logo + keybinding
        # hints with a theme-aware text subtitle via ctx.ui.setHeader() on
        # session_start. See the file's header
        # comment for the upstream reference and gotchas. Pairs with
        # `quietStartup = true;` above to give a minimal startup.
        ".pi/agent/extensions/custom-header.ts".source = ./config/extensions/custom-header.ts;

        # Live footer metric: wall-clock time spent in the current agent run.
        ".pi/agent/extensions/agent-time.ts".source = ./config/extensions/agent-time.ts;

        # pi-fast global config: Fast mode on by default for eligible models
        # (/fast still toggles per session). Costs more than standard speed.
        ".pi/agent/extensions/fast.json".text = builtins.toJSON {
          enabled = true;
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

        # shortcut: Once Pi ships GPT-6.3 Astra, keep only the contextWindow
        # modelOverride for the Codex maximum (https://developers.openai.com/codex/models).
        ".pi/agent/models.json".text = builtins.toJSON {
          providers.openai-codex.models = [
            {
              id = "gpt-6.3-astra";
              name = "GPT-6.3 Astra";
              api = "openai-codex-responses";
              baseUrl = "https://chatgpt.com/backend-api";
              reasoning = true;
              input = [
                "text"
                "image"
              ];
              cost = {
                input = 8;
                output = 40;
                cacheRead = 0.4;
                cacheWrite = 10;
                tiers = [
                  {
                    inputTokensAbove = 272000;
                    input = 16;
                    output = 60;
                    cacheRead = 0.8;
                    cacheWrite = 20;
                  }
                ];
              };
              contextWindow = 872000;
              maxTokens = 128000;
              thinkingLevelMap = {
                off = null;
                minimal = "low";
                low = "low";
                medium = "medium";
                high = "high";
                xhigh = "xhigh";
                max = "max";
              };
            }
          ];
        };

        ".pi/agent/AGENTS.md".source = ../config/AGENTS.md;

        ".pi/agent/prompts" = {
          source = ./config/prompts;
          recursive = true;
        };

      };

      programs.zsh.shellAliases = {
        p = "pi";
      };
    };
}
