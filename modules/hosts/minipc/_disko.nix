# Installed disk only. Do not provision another plaintext root or swap.
# See docs/maintenance.md#mini-pc-encryption before changing these boot targets.
{
  disko.devices.disk.system.content.partitions = {
    efi.uuid = "47b85e9d-458e-416b-84a8-abd567191cdd";
    root = {
      uuid = "9a1bf3d5-3212-45e1-82d4-14bd9351d031";
      label = "root";
      # Keep swap last as on the installed disk (8.8 GiB there).
      end = "-9G";
      content = {
        type = "filesystem";
        format = "ext4";
        mountpoint = "/";
      };
    };
    swap = {
      uuid = "0052d029-48d9-4c35-af9d-cc02f42b80f9";
      type = "8200";
      size = "100%";
      content.type = "swap";
    };
  };
}
