{ config, lib, ... }:
let
  # My own key, held in 1Password and on no machine's disk: how the phone
  # logs in, and the way in when a machine's own key is gone.
  personalKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFWnvoxNfnjA+u4YQy6/nmnpywOJeLngB4Jz1aB1Q1It";
  # Only a machine I work from logs in to others: the workstation role is
  # what gives a host a login key (`hosts.<name>.sshKey`, see
  # `just ssh-rotate`). A machine that only hosts services has none, so
  # nothing running on it can reach the rest.
  isWorkstation = host: lib.any (f: f.name == "workstation") host.selected;
  # Hosts whose sshKey and role disagree.
  mismatched = lib.attrNames (
    lib.filterAttrs (_: h: (h.sshKey != null) != isWorkstation h) config.hosts
  );
  fleetKeys =
    assert lib.assertMsg (
      mismatched == [ ]
    ) "a host declares an sshKey exactly when it has the workstation role; fix: ${toString mismatched}";
    [ personalKey ] ++ lib.filter (k: k != null) (lib.mapAttrsToList (_: h: h.sshKey) config.hosts);
  # Keys only, no root, and only the keys declared here:
  # a hand-added ~/.ssh/authorized_keys is ignored.
  server =
    { host, ... }:
    {
      services.openssh.enable = true;
      users.users.${host.login}.openssh.authorizedKeys.keys = fleetKeys;
    };
in
{
  features.sshd = {
    darwin = {
      imports = [ server ];
      # nix-darwin's own AuthorizedKeysCommand still serves the declared keys.
      services.openssh.extraConfig = ''
        PasswordAuthentication no
        KbdInteractiveAuthentication no
        PermitRootLogin no
        AuthorizedKeysFile none
      '';
    };
    nixos =
      { pkgs, ... }:
      {
        imports = [ server ];
        # Ghostty clients send TERM=xterm-ghostty; its ssh-terminfo only covers
        # SSH from integrated shells, so ship the entry system-wide (root too).
        environment.systemPackages = [ pkgs.ghostty.terminfo ];
        services.openssh.settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
        };
        services.openssh.authorizedKeysInHomedir = false;
      };
  };
}
