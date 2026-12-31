{ config, ... }:
let
  claudeToken = import ./_claude-token.nix;
  models = import ./_models.nix;
  inherit (config) hosts;
in
{
  features.agents.includes = with config.features; [
    pi
    paths
  ];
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
      # Bundle runtime skill files into one store tree, omitting provenance and tests.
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
      skillFragments =
        manifest:
        let
          parts = builtins.split "@([A-Za-z_][A-Za-z0-9_'-]*)@" (builtins.readFile manifest);
          names = map builtins.head (builtins.filter builtins.isList parts);
        in
        lib.genAttrs names (name: lib.removeSuffix "\n" (builtins.readFile ./fragments/${name}.md));
      skillFiles = lib.foldl' (
        files: source:
        let
          name = baseNameOf source;
          manifest = source + "/SKILL.md";
          fragments = skillFragments manifest;
          runtimeDir = "${runtimeSkills}/${lib.path.removePrefix ./skills source}";
          notices = source + "/NOTICES";
        in
        assert lib.assertMsg (builtins.pathExists manifest) "Missing ${toString manifest}";
        lib.attrsets.unionOfDisjoint files (
          {
            ".agents/skills/${name}" = {
              source =
                if fragments != { } then
                  pkgs.linkFarm "skill-${name}" (
                    lib.mapAttrs (file: _: "${runtimeDir}/${file}") (builtins.readDir runtimeDir)
                    // {
                      "SKILL.md" = pkgs.replaceVars manifest fragments;
                    }
                  )
                else
                  runtimeDir;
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
      xdg.configFile."opencode/AGENTS.md".source = instructions;

      home.file = lib.attrsets.unionOfDisjoint skillFiles {
        # Harnesses can inject the text without its source path.
        ".agents/AGENTS.md".text =
          builtins.replaceStrings [ "](instructions/" ] [ "](${agentsDir}/instructions/" ]
            (builtins.readFile ./AGENTS.md + "\n" + models.delegation);
        ".agents/instructions".source = pkgs.linkFarm "agent-instructions" (
          lib.mapAttrs (name: _: ./instructions + "/${name}") (builtins.readDir ./instructions)
          // {
            "fleet.md" = pkgs.replaceVars ./instructions/fleet.md {
              inherit (config) dotfiles;
              hosts = lib.concatMapAttrsStringSep "\n" (
                name: host:
                "- `${name}` (${host.system})"
                + lib.optionalString (host.description != "") " — ${host.description}"
              ) hosts;
            };
          }
        );

        ".pi/agent/AGENTS.md".source = instructions;

        ".agents/skills/herdr" = {
          source = "${pkgs.herdr}/share/skills/herdr/herdr";
          recursive = true;
        };
      };
    };
}
