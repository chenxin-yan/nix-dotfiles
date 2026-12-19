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
      # Older T3 releases still launch agy_acp_server rather than `agy acp`.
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
        # T3 links these paths into Antigravity’s private profile.
        ".gemini/AGENTS.md".source = instructions;
        ".gemini/config/skills".source = config.lib.file.mkOutOfStoreSymlink "${agentsDir}/skills";

        ".agents/skills/herdr" = {
          source = "${pkgs.herdr}/share/skills/herdr/herdr";
          recursive = true;
        };
      };
    };
}
