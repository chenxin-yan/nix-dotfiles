{ config, ... }:
{
  hosts.macbook = {
    system = "aarch64-darwin";
    description = "Personal MacBook for everyday use and side projects.";
    login = "yanchenxin";
    sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPFHerritB5wn+fHfGfjZIcBtvyhAxUIVJhzqGCxGuhH";
    hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILWPwldEec8fXHXQVExXb+Wix89Sxs5fOxxYCrShl+aI";

    features = with config.features; [
      workstation
      t3-fast-sync
      desktop
      t3code
      aerospace
    ];

    # Not on macOS 26, which OmniWM needs.
    exclude = with config.features; [ omniwm ];

    darwin =
      { host, ... }:
      {
        # Used for backwards compatibility, please read the changelog before changing.
        # $ darwin-rebuild changelog
        system.stateVersion = 6;

        users.users.${host.login} = {
          home = "/Users/${host.login}";
          uid = 501;
        };
      };

    homeManager = {
      home.stateVersion = "25.05";
    };
  };
}
