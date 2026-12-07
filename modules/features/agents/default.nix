{ config, inputs, ... }:
let
  claudeToken = import ./_claude-token.nix;
in
{
  # Skill sources, tracking each default branch (pi reads ponytail too).
  flake-file.inputs = {
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    vercel-skills = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    pstack = {
      url = "github:backnotprop/pstack";
      flake = false;
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    humanlayer-skills = {
      url = "github:humanlayer/skills";
      flake = false;
    };
    caldo-skills = {
      url = "github:caldoai/skills";
      flake = false;
    };
  };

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
      ponytailSkills = [
        "ponytail"
        "ponytail-review"
        "ponytail-audit"
        "ponytail-debt"
        "ponytail-gain"
        "ponytail-help"
      ];
      ponytailSkillFiles = lib.listToAttrs (
        map (
          s:
          lib.nameValuePair ".agents/skills/${s}" {
            source = "${inputs.ponytail}/skills/${s}";
            recursive = true;
          }
        ) ponytailSkills
      );
      # Ponytail's always-on ruleset for Codex, which only gets its skills.
      # Pi and Claude Code get it from their plugin hooks, so it stays out of
      # the shared AGENTS.md.
      instructions = pkgs.concatText "AGENTS.md" [
        ./config/AGENTS.md
        "${inputs.ponytail}/AGENTS.md"
      ];
    in
    {
      programs.claude-code = {
        enable = true;
        # Claude Code prefers this over its own /login.
        package = claudeToken.wrap { inherit pkgs osConfig; } "CLAUDE_CODE_OAUTH_TOKEN" pkgs.claude-code;
        context = ./config/AGENTS.md;
        # Claude Code writes settings.json itself (/config, /model, plugin
        # state), so declared keys are merged in at activation instead.
        mutableSettings = true;
        # Claude Code installs enabled plugins from this marketplace on launch,
        # reading them in place from the pinned store path.
        marketplaces.ponytail = inputs.ponytail;
        settings = {
          model = "opus[1m]";
          effortLevel = "high";
          enabledPlugins."ponytail@ponytail" = true;
          # The plugin brings its hooks (levels, subagent rules, band); its
          # skills would duplicate the ~/.agents/skills copies shared with pi
          # and Codex. A bare name would turn off both copies. Cost: the band's
          # level/review/audit buttons call the plugin's copies and do nothing.
          skillOverrides = lib.genAttrs (map (s: "ponytail:${s}") ponytailSkills) (_: "off");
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
        # Pi's researcher and evidence-auditor roles; Claude's built-in
        # Explore and general-purpose agents cover scout and worker.
        agentsDir = ./config/claude-agents;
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

      home.file = ponytailSkillFiles // {
        # programs.codex.context would need an eval-time read of the pinned source.
        ".codex/AGENTS.md".source = instructions;

        ".agents/skills" = {
          source = ./config/skills;
          recursive = true;
        };
        ".claude/skills".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.agents/skills";

        ".agents/skills/doc-coauthoring" = {
          source = "${inputs.anthropic-skills}/skills/doc-coauthoring";
          recursive = true;
        };
        ".agents/skills/frontend-design" = {
          source = "${inputs.anthropic-skills}/skills/frontend-design";
          recursive = true;
        };
        ".agents/skills/web-design-guidelines" = {
          source = "${inputs.vercel-skills}/skills/web-design-guidelines";
          recursive = true;
        };
        ".agents/skills/writing-for-agents" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/writing-for-agents";
          recursive = true;
        };
        ".agents/skills/typescript-best-practices" = {
          source = "${inputs.pstack}/skills/typescript-best-practices";
          recursive = true;
        };
        ".agents/skills/principle-type-system-discipline" = {
          source = "${inputs.pstack}/skills/principle-type-system-discipline";
          recursive = true;
        };
        ".agents/skills/principle-boundary-discipline" = {
          source = "${inputs.pstack}/skills/principle-boundary-discipline";
          recursive = true;
        };
        ".agents/skills/technical-writing" = {
          source = "${inputs.pstack}/skills/technical-writing";
          recursive = true;
        };
        ".agents/skills/unslop" = {
          source = "${inputs.pstack}/skills/unslop";
          recursive = true;
        };
        ".agents/skills/benchmark-checklist" = {
          source = "${inputs.pstack}/skills/benchmark-checklist";
          recursive = true;
        };
        ".agents/skills/principle-explain-the-number" = {
          source = "${inputs.pstack}/skills/principle-explain-the-number";
          recursive = true;
        };
        ".agents/skills/grill-me" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/grill-me";
          recursive = true;
        };
        ".agents/skills/grilling" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/grilling";
          recursive = true;
        };
        ".agents/skills/handoff" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/handoff";
          recursive = true;
        };
        ".agents/skills/skill-creator" = {
          source = "${inputs.anthropic-skills}/skills/skill-creator";
          recursive = true;
        };
        ".agents/skills/herdr" = {
          source = "${pkgs.herdr}/share/skills/herdr/herdr";
          recursive = true;
        };

        ".agents/skills/ask-matt" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/ask-matt";
          recursive = true;
        };
        ".agents/skills/code-review" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/code-review";
          recursive = true;
        };
        ".agents/skills/codebase-design" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/codebase-design";
          recursive = true;
        };
        ".agents/skills/diagnosing-bugs" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/diagnosing-bugs";
          recursive = true;
        };
        ".agents/skills/domain-modeling" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/domain-modeling";
          recursive = true;
        };
        ".agents/skills/grill-with-docs" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/grill-with-docs";
          recursive = true;
        };
        ".agents/skills/implement" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/implement";
          recursive = true;
        };
        ".agents/skills/implement-spec" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/implement-spec";
          recursive = true;
        };
        ".agents/skills/improve-codebase-architecture" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/improve-codebase-architecture";
          recursive = true;
        };
        ".agents/skills/pr" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/pr";
          recursive = true;
        };
        ".agents/skills/prototype" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/prototype";
          recursive = true;
        };
        ".agents/skills/research" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/research";
          recursive = true;
        };
        ".agents/skills/retro" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/retro";
          recursive = true;
        };
        ".agents/skills/setup-matt-pocock-skills" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/setup-matt-pocock-skills";
          recursive = true;
        };
        ".agents/skills/tdd" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/tdd";
          recursive = true;
        };
        ".agents/skills/to-spec" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/to-spec";
          recursive = true;
        };
        ".agents/skills/to-tickets" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/to-tickets";
          recursive = true;
        };
        ".agents/skills/triage" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/triage";
          recursive = true;
        };
        ".agents/skills/wayfinder" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/wayfinder";
          recursive = true;
        };
        ".agents/skills/wizard" = {
          source = "${inputs.mattpocock-skills}/skills/engineering/wizard";
          recursive = true;
        };
        ".agents/skills/teach" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/teach";
          recursive = true;
        };
        ".agents/skills/to-questionnaire" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/to-questionnaire";
          recursive = true;
        };
        ".agents/skills/wait-what" = {
          source = "${inputs.mattpocock-skills}/skills/productivity/wait-what";
          recursive = true;
        };

        ".agents/skills/narrow-react-prop-types" = {
          source = "${inputs.humanlayer-skills}/plugins/narrow-react-prop-types/skills/narrow-react-prop-types";
          recursive = true;
        };
        ".agents/skills/show-me" = {
          source = "${inputs.humanlayer-skills}/plugins/show-me/skills/show-me";
          recursive = true;
        };

        ".agents/skills/untangle-codebase" = {
          source = "${inputs.caldo-skills}/skills/untangle-codebase";
          recursive = true;
        };
        ".agents/skills/prune-tests" = {
          source = "${inputs.caldo-skills}/skills/prune-tests";
          recursive = true;
        };

      };
    };
}
