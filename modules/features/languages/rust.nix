{
  features.rust.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        rustc
        cargo
        clippy
        rustfmt
        rust-analyzer
      ];
    };
}
