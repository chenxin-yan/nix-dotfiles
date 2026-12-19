{ config, ... }:
{
  disko.devices.disk.system.content.partitions = {
    efi.uuid = "ba540f5e-e79d-4ca9-8198-f13af7eeef1a";
    root = {
      uuid = "0644c44e-5125-4041-86ec-81fc78a64f1b";
      label = "root";
      size = "100%";
      content = {
        type = "luks";
        name = "cryptroot";
        extraFormatArgs = [
          "--type"
          "luks2"
        ];
        settings = {
          # Permit SSD trim at the cost of revealing which blocks are free.
          allowDiscards = true;
          # The TPM policy requires PCR 15 to be zero. Extend it at unlock
          # so the key can't be requested again by a substituted root.
          # Measurement disables the implicit TPM token plugin.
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

  # Use only the unlocked mapper for root and resume. A filesystem UUID
  # can be copied onto an unencrypted disk, and HibernateLocation in EFI
  # can be rewritten. Keep resume= in the signed command line.
  boot.resumeDevice = config.fileSystems."/".device;
  assertions = [
    {
      assertion =
        config.fileSystems."/".device == "/dev/mapper/cryptroot"
        && config.boot.resumeDevice == "/dev/mapper/cryptroot";
      message = "Framework root and resume must both use the unlocked cryptroot mapper.";
    }
  ];
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 64 * 1024;
    }
  ];
  # First physical page of this swapfile. Remeasure after recreating it.
  boot.kernelParams = [ "resume_offset=78739456" ];
}
