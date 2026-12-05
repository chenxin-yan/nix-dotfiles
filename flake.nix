# DO-NOT-EDIT. This file was auto-generated using github:denful/flake-file.
# Use `nix run .#write-flake` to regenerate it.
{
  description = "Chenxin's dotfiles: nix-darwin, NixOS and Home Manager for all my machines";

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);

  inputs = {
    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };
    caldo-skills = {
      url = "github:caldoai/skills";
      flake = false;
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    eisvogel = {
      url = "github:Wandmalfarbe/pandoc-latex-template";
      flake = false;
    };
    flake-file.url = "github:denful/flake-file";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:NousResearch/hermes-agent";
      inputs.home-manager.follows = "home-manager";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    humanlayer-skills = {
      url = "github:humanlayer/skills";
      flake = false;
    };
    import-tree.url = "github:denful/import-tree";
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    openlogi-feed = {
      url = "https://updates.openlogi.org/channels/stable/latest.json";
      flake = false;
    };
    pi-catppuccin = {
      url = "github:otahontas/pi-coding-agent-catppuccin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
    pstack = {
      url = "github:backnotprop/pstack";
      flake = false;
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sourcesans = {
      url = "git+https://gitlab.com/slxh/latex/sourcesans?shallow=1";
      flake = false;
    };
    vercel-skills = {
      url = "github:vercel-labs/agent-skills";
      flake = false;
    };
    vim-herdr-navigation = {
      url = "github:paulbkim-dev/vim-herdr-navigation";
      flake = false;
    };
    yazi-compress = {
      url = "github:KKV9/compress.yazi";
      flake = false;
    };
    yazi-omp = {
      url = "github:saumyajyoti/omp.yazi";
      flake = false;
    };
    yazi-system-clipboard = {
      url = "github:orhnk/system-clipboard.yazi";
      flake = false;
    };
  };
}
