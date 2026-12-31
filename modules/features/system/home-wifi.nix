# Opt in per host: selecting this feature also grants access to the Wi-Fi secret.
{ config, ... }:
{
  features.home-wifi = {
    includes = [ config.features.secrets ];

    nixos =
      { config, ... }:
      {
        sops.secrets.home-wifi.restartUnits = [ "NetworkManager-ensure-profiles.service" ];

        networking.networkmanager = {
          enable = true;
          ensureProfiles = {
            environmentFiles = [ config.sops.secrets.home-wifi.path ];
            profiles.home-wifi = {
              connection = {
                id = "home-wifi";
                type = "wifi";
              };
              wifi = {
                mode = "infrastructure";
                ssid = "$HOME_WIFI_SSID";
              };
              wifi-security = {
                key-mgmt = "wpa-psk";
                psk = "$HOME_WIFI_PASSWORD";
              };
              ipv4.method = "auto";
              ipv6.method = "auto";
            };
          };
        };
      };
  };
}
