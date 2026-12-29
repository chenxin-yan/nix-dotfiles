{
  features.t3code = {
    # Keep the native updater on macOS; Linux updates with nixpkgs.
    darwin.homebrew.casks = [ "t3-code" ];

    homeManager =
      { pkgs, ... }:
      {
        home.packages = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.t3code ];
      };
  };
}
