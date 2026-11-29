# Garbage collection with `nh clean all`, which also expires stale direnv and
# result gcroots, plus store optimisation. `just clean` reads the retention
# back from the host's evaluated programs.nh.clean.extraArgs.
let
  policy = {
    programs.nh.clean = {
      enable = true;
      # --keep is a floor so a host that rarely rebuilds isn't cut down to
      # its current generation by age alone.
      extraArgs = "--keep-since 14d --keep 3";
    };
    nix.optimise.automatic = true;
  };
in
{
  features.nix-gc = {
    darwin = policy;
    nixos = policy;
  };
}
