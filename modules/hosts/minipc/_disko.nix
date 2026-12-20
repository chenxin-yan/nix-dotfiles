{ config, ... }:
{
  disko.devices.disk.system.content.partitions = {
    efi.uuid = "47b85e9d-458e-416b-84a8-abd567191cdd";
    root = {
      label = "minipc-root";
      size = "100%";
      content = {
        type = "luks";
        name = "cryptroot";
        extraFormatArgs = [
          "--type"
          "luks2"
        ];
        # Use the TPM explicitly and extend PCR 15 after unlocking cryptroot.
        settings = {
          crypttabExtraOpts = [
            "tpm2-device=auto"
            "tpm2-measure-pcr=yes"
          ];
        };
        content = {
          type = "filesystem";
          format = "ext4";
          mountpoint = "/";
        };
      };
    };
  };

  assertions = [
    {
      assertion = config.fileSystems."/".device == "/dev/mapper/cryptroot";
      message = "The mini PC must mount the unlocked LUKS mapper.";
    }
  ];
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 9 * 1024;
    }
  ];
  boot.kernelParams = [ "noresume" ];
  systemd.sleep.settings.Sleep.AllowHibernation = false;
}
