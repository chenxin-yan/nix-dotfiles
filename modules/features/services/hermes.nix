# Hermes Agent: the messaging gateway, as a user service of the login. State stays mutable in ~/.hermes; Nix owns the package, the
# units and .env.
{ inputs, config, ... }:
{
  flake-file.inputs.hermes-agent = {
    url = "github:NousResearch/hermes-agent";
    inputs.home-manager.follows = "home-manager";
  };

  features.hermes = {
    includes = [ config.features.secrets ];

    # Every .env line that isn't a host path, as one dotenv secret: API keys,
    # tokens and the Discord allow-list. They belong to this machine's
    # Hermes, so they live in its own secrets file.
    nixos =
      { config, host, ... }:
      {
        sops.secrets.hermes-env = {
          sopsFile = ../../../secrets/hosts/${config.networking.hostName}.yaml;
          owner = host.login;
        };

        # The Claude token the agents share (see ../agents/_claude-token.nix),
        # as the dotenv line Hermes reads.
        sops.secrets.claude-oauth-token = { };
        sops.templates.hermes-claude-env = {
          owner = host.login;
          content = "ANTHROPIC_TOKEN=${config.sops.placeholder.claude-oauth-token}\n";
        };
      };

    homeManager =
      { osConfig, pkgs, ... }:
      {
        imports = [ inputs.hermes-agent.homeManagerModules.default ];

        # Activation copies the secret into ~/.hermes/.env, and a changed
        # secret alone doesn't rerun it. Tying the unit to the secrets file
        # makes a new value reach .env and restarts it.
        systemd.user.services.hermes-agent.Unit.X-Restart-Triggers = [
          osConfig.sops.secrets.hermes-env.sopsFileHash
          osConfig.sops.secrets.claude-oauth-token.sopsFileHash
        ];

        programs.hermes-agent.enable = true;

        services.hermes-agent = {
          enable = true;
          gateway.enable = true;
          environmentFiles = [
            osConfig.sops.secrets.hermes-env.path
            osConfig.sops.templates.hermes-claude-env.path
          ];
          settings.browser.executable_path = "${pkgs.chromium}/bin/chromium";
          extraPackages = with pkgs; [
            agent-browser
            gh
            gogcli
            git
            chromium
            ffmpeg
            nodejs
            # The Google skills read google_token.json; this picks the account.
            (writeShellScriptBin "gswitch" ''
              set -eu
              dir="''${HERMES_HOME:-$HOME/.hermes}"
              src="$dir/google_token.''${1:?usage: gswitch <account>}.json"
              [ -f "$src" ] || { echo "gswitch: no $src" >&2; exit 1; }
              install -m 600 "$src" "$dir/google_token.json"
              echo "active Google account: $1"
            '')
          ];
        };
      };
  };
}
