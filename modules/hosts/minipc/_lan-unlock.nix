# The normal SSH and Tailscale services are on the locked filesystem.
{ clientKey }:
{ config, ... }:
let
  unlock = "/bin/systemd-tty-ask-password-agent --query";
in
{
  boot.initrd = {
    kernelModules = [
      "realtek"
      "r8169"
    ];
    network = {
      enable = true;
      ssh = {
        enable = true;
        port = 2222;
        # This key goes into the unencrypted initrd. Never reuse the SOPS host key.
        hostKeys = [ "/etc/secrets/initrd/minipc-ssh-ed25519" ];
        authorizedKeys = [ ''restrict,pty,command="${unlock}" ${clientKey}'' ];
        extraConfig = ''
          AddressFamily inet
          PermitRootLogin forced-commands-only
          DisableForwarding yes
          PermitTunnel no
          PermitUserRC no
          ForceCommand ${unlock}
        '';
      };
    };
    systemd = {
      extraBin.systemd-tty-ask-password-agent = "${config.boot.initrd.systemd.package}/bin/systemd-tty-ask-password-agent";
      network.networks."10-minipc-early" = {
        matchConfig.Driver = "r8169";
        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = false;
          LinkLocalAddressing = "no";
        };
        dhcpV4Config.ClientIdentifier = "mac";
      };
    };
  };
}
