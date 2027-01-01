# Hermes Agent: the messaging gateway, as a user service of the login. State stays mutable in ~/.hermes; Nix owns the package, the
# units and .env.
{ inputs, config, ... }:
{
  flake-file.inputs.hermes-agent = {
    url = "github:NousResearch/hermes-agent";
    inputs.home-manager.follows = "home-manager";
  };

  # TODO: Drop this 0.41.1 pin once nixpkgs' agent-browser builds on the Pi.
  # 0.45.0 exits before its installer can check the CA on Linux ARM64, failing
  # the TLS test. Upstream fix: https://github.com/vercel-labs/agent-browser/pull/2773
  flake-file.inputs.hermes-browser-nixpkgs.url = "github:nixos/nixpkgs/1e69be93f90631933f1b6cb823bc985c152d2575";

  features.hermes = {
    includes = [ config.features.secrets ];

    # Every .env line that isn't a host path, as one dotenv secret: API keys,
    # tokens and the Discord allow-list.
    nixos =
      { config, host, ... }:
      {
        sops.secrets.hermes-env.owner = host.login;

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
          # The default model. Managed mode refuses `hermes config set`, so
          # declare it here. Activation deep-merges these keys over
          # config.yaml: a runtime change to them lasts only until the next
          # activation, and the other aliases there stay.
          settings.model = {
            default = "gpt-6.3-astra";
            provider = "openai-codex";
            base_url = "https://chatgpt.com/backend-api/codex";
            aliases.gpt6 = "openai-codex/gpt-6.3-astra";
          };
          extraPackages = with pkgs; [
            inputs.hermes-browser-nixpkgs.legacyPackages.${pkgs.stdenv.hostPlatform.system}.agent-browser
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
