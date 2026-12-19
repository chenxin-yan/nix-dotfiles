{ inputs, ... }:
{
  flake-file.inputs.disko = {
    url = "github:nix-community/disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  features.disko.nixos = {
    imports = [ inputs.disko.nixosModules.disko ];

    # Only the installer selects a physical drive (disko-install --disk system).
    # Each host supplies the GPT partition UUIDs already on its disk.
    disko.devices.disk.system.content = {
      type = "gpt";
      partitions.efi = {
        priority = 1;
        type = "EF00";
        label = "EFI";
        size = "1G";
        content = {
          type = "filesystem";
          format = "vfat";
          mountpoint = "/boot";
          mountOptions = [
            "fmask=0077"
            "dmask=0077"
          ];
        };
      };
    };
  };
}
