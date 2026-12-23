{
  disko.devices.disk.system.content.partitions = {
    efi.uuid = "47b85e9d-458e-416b-84a8-abd567191cdd";
    root = {
      uuid = "f78c4b47-0358-4bd5-9c5d-4f19ffb34ac4";
      label = "minipc-root";
      size = "100%";
      content = {
        type = "filesystem";
        format = "ext4";
        mountpoint = "/";
      };
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 9 * 1024;
    }
  ];
  boot.kernelParams = [ "noresume" ];
  systemd.sleep.settings.Sleep.AllowHibernation = false;
}
