let
  app.programs._1password-gui.enable = true;
in
{
  features._1password = {
    darwin = app;
    nixos =
      {
        host,
        config,
        lib,
        ...
      }:
      {
        imports = [ app ];
        # NixOS only: polkit lets this user unlock op and the browser through the app.
        programs._1password-gui.polkitPolicyOwners = [ host.login ];

        # Start hidden in the tray at login so op unlock is ready. systemd's xdg-autostart generator reads /etc/xdg/autostart.
        environment.etc."xdg/autostart/1password.desktop".text = ''
          [Desktop Entry]
          Type=Application
          Name=1Password
          Exec=${lib.getExe config.programs._1password-gui.package} --silent
        '';
      };
  };
}
