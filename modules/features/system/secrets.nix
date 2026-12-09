{ inputs, lib, ... }:
let
  settings = {
    # One secret, one file, holding the secret under its own name. Which
    # hosts can decrypt it follows from who declares it (modules/flake/sops.nix).
    options.sops.secrets = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }:
          {
            sopsFile = lib.mkDefault (../../../secrets + "/${name}.yaml");
          }
        )
      );
    };
    config.sops = {
      # Explicit because the NixOS default is empty when sshd is off.
      age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      # Only the ed25519 key is a recipient; don't import the RSA one as GPG.
      gnupg.sshKeyPaths = [ ];
    };
  };
in
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  features.secrets = {
    darwin.imports = [
      inputs.sops-nix.darwinModules.sops
      settings
    ];
    nixos.imports = [
      inputs.sops-nix.nixosModules.sops
      settings
    ];
    # For the `just secret*` recipes.
    homeManager =
      { pkgs, ... }:
      {
        home.packages = with pkgs; [
          sops
          ssh-to-age
          jq
        ];
      };
  };
}
