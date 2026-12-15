{ config, ... }:
let
  claudeToken = import ./_claude-token.nix;
  models = import ./_models.nix;
in
{
  features.agents.includes = with config.features; [ pi ];
  features.agents.darwin = claudeToken.declareSecret;
  features.agents.nixos = claudeToken.declareSecret;

  features.agents.homeManager =
    {
      config,
      osConfig,
      pkgs,
      lib,
      ...
    }:
    let
      # Only skills/<group>/<name> is installable, never nested examples or fixtures.
      directories =
        dir:
        lib.mapAttrsToList (name: _: dir + "/${name}") (
          lib.filterAttrs (_: kind: kind == "directory") (builtins.readDir dir)
        );
      skillDirs = lib.concatMap directories (directories ./skills);
      # Keep relative links between skills intact in the store.
      runtimeSkills = builtins.path {
        path = ./skills;
        filter =
          path: _:
          !(builtins.elem (baseNameOf path) [
            "NOTICES"
            "UPSTREAM.toml"
            "tests"
          ]);
      };
      skillFiles = lib.foldl' (
        files: source:
        let
          name = baseNameOf source;
          manifest = source + "/SKILL.md";
          notices = source + "/NOTICES";
        in
        assert lib.assertMsg (builtins.pathExists manifest) "Missing ${toString manifest}";
        lib.attrsets.unionOfDisjoint files (
          {
            ".agents/skills/${name}" = {
              source = "${runtimeSkills}/${lib.path.removePrefix ./skills source}";
              recursive = true;
            };
          }
          // lib.optionalAttrs (builtins.pathExists notices) {
            ".agents/notices/${name}/NOTICES".source = notices;
          }
        )
      ) { } skillDirs;

      agentsDir = "${config.home.homeDirectory}/.agents";
      instructions = config.lib.file.mkOutOfStoreSymlink "${agentsDir}/AGENTS.md";
    in
    {
      programs.claude-code = {
        enable = true;
        # Claude Code prefers this over its own /login.
        package = claudeToken.wrap { inherit pkgs osConfig; } "CLAUDE_CODE_OAUTH_TOKEN" pkgs.claude-code;
        # Claude Code writes settings.json itself (/config, /model, plugin
        # state), so declared keys are merged in at activation instead.
        mutableSettings = true;
        settings = {
          model = "opus[1m]";
          effortLevel = "high";
          env = {
            DISABLE_TELEMETRY = "1";
            DISABLE_ERROR_REPORTING = "1";
          };
          # herdr's Claude integration, pinned to the installed herdr instead
          # of `herdr integration install claude`.
          hooks.SessionStart = [
            {
              matcher = "^(startup|resume|clear|compact|fork)$";
              hooks = [
                {
                  type = "command";
                  command = "bash '${config.programs.claude-code.configDir}/hooks/herdr-agent-state.sh' session";
                  timeout = 10;
                }
              ];
            }
          ];
        };
        hooks."herdr-agent-state.sh" = "${pkgs.herdr}/share/herdr/integrations/claude/herdr-agent-state.sh";
      };

      # Codex reads skills from ~/.agents/skills natively. Auth: `codex login`.
      programs.codex.enable = true;

      # Google's Antigravity agent TUI (`agy`). Auth: sign in on first launch.
      # antigravity-acp is the standalone ACP server T3 Code runs; point T3's
      # Antigravity binary path at agy_acp_server (it needs the sibling harness).
      home.packages = [
        pkgs.antigravity-cli
        pkgs.antigravity-acp
      ];

      xdg.configFile."opencode/AGENTS.md".source = instructions;

      home.file = lib.attrsets.unionOfDisjoint skillFiles {
        # Harnesses can inject the text without its source path.
        ".agents/AGENTS.md".text =
          builtins.replaceStrings [ "](instructions/" ] [ "](${agentsDir}/instructions/" ]
            (builtins.readFile ./AGENTS.md + "\n" + models.delegation);
        ".agents/instructions".source = ./instructions;

        ".pi/agent/AGENTS.md".source = instructions;
        ".codex/AGENTS.md".source = instructions;
        "${config.programs.claude-code.configDir}/CLAUDE.md".source = instructions;
        "${config.programs.claude-code.configDir}/skills".source =
          config.lib.file.mkOutOfStoreSymlink "${agentsDir}/skills";

        ".agents/skills/herdr" = {
          source = "${pkgs.herdr}/share/skills/herdr/herdr";
          recursive = true;
        };
      };
    };
}
