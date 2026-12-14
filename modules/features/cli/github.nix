{
  features.github.homeManager =
    { pkgs, ... }:
    {
      programs.gh = {
        enable = true;
        extensions = [ pkgs.gh-stack ];

        settings = {
          git_protocol = "ssh";
          aliases.co = "pr checkout";
        };
      };

      programs.gh-dash.enable = true;
    };
}
