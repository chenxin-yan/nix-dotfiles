# flake.nix is generated from the `flake-file.inputs` each module declares
# next to its use. After changing any of them: `just write-flake`.
{ inputs, ... }:
{
  imports = [ inputs.flake-file.flakeModules.default ];

  flake-file = {
    description = "Chenxin's dotfiles: nix-darwin, NixOS and Home Manager for all my machines";
    outputs = "dendritic";

    inputs = {
      flake-file.url = "github:denful/flake-file";
      nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
      flake-parts = {
        url = "github:hercules-ci/flake-parts";
        inputs.nixpkgs-lib.follows = "nixpkgs";
      };
      import-tree.url = "github:denful/import-tree";
    };
  };
}
