{ config, inputs, ... }:
{
  flake-file.inputs = {
    eisvogel = {
      url = "github:Wandmalfarbe/pandoc-latex-template";
      flake = false;
    };
    # Eisvogel >= 3.5 loads the `sourcesans` LaTeX package, which is missing
    # from tectonic's frozen TeX Live 2022 bundle (and nixpkgs' TL 2025).
    # Under XeTeX it only needs the .sty plus the OTFs, so the eisvogel
    # defaults add them to tectonic's search path. Drop once tectonic's
    # bundle ships it.
    sourcesans = {
      url = "git+https://gitlab.com/slxh/latex/sourcesans?shallow=1";
      flake = false;
    };
  };

  features.pandoc.includes = with config.features; [ latex ];

  features.pandoc.homeManager =
    { pkgs, ... }:
    let
      inherit (inputs) eisvogel sourcesans;

      academicDefaults = pkgs.writeText "academic.yaml" (
        builtins.toJSON {
          cite-method = "biblatex";
          embed-resources = true;
          from = "markdown";
          reference-location = "block";
          verbosity = "ERROR";
          pdf-engine = "tectonic";
          to = "pdf";
          variables = {
            geometry = "margin=1in";
          };
        }
      );

      eisvogelDefaults = pkgs.writeText "eisvogel.yaml" (
        builtins.toJSON {
          template = "eisvogel.latex";
          pdf-engine = "tectonic";
          pdf-engine-opts = [
            "-Zsearch-path=${sourcesans}/tex/latex/sourcesans"
            "-Zsearch-path=${sourcesans}/fonts/opentype/adobe/sourcesans"
          ];
        }
      );
    in
    {
      programs.pandoc.enable = true;

      xdg.dataFile = {
        "pandoc/templates" = {
          source = "${eisvogel}/template-multi-file";
          recursive = true;
        };
        "pandoc/defaults/academic.yaml".source = academicDefaults;
        "pandoc/defaults/eisvogel.yaml".source = eisvogelDefaults;
      };
    };
}
