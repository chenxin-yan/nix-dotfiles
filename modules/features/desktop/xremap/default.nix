# xremap translates Mac shortcut habits into Linux ones (Super+C → Ctrl+C,
# skipping terminals), following the focused app through niri's IPC. It sits
# above kanata: kanata's virtual keyboard and every external keyboard pass
# through it. Linux only.
#
# Two instances, because xremap's virtual keyboard copies the bus of the first
# keyboard it grabs, and libinput takes a PS/2-bus keyboard for the built-in
# one. Any key from a "built-in" keyboard while the lid is closed makes
# libinput report the lid open, so with one instance typing on the Voyager
# woke the closed laptop panel. Keep Kanata on PS/2 for disable-while-typing.
# TODO: use one instance if xremap can preserve the bus per input keyboard.
{ config, ... }:
{
  features.xremap.includes = with config.features; [ paths ];

  features.xremap.nixos =
    { host, ... }:
    {
      # Read keyboards and create the remapped one as the login user. That
      # user's processes can also read keystrokes; xremap's documented
      # trade-off for following the focused window from the user session.
      hardware.uinput.enable = true;
      users.users.${host.login}.extraGroups = [
        "input"
        "uinput"
      ];
    };

  features.xremap.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      service = opts: {
        Unit = {
          Description = "xremap: Mac-style shortcuts in Linux apps (${opts.description})";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = lib.escapeShellArgs (
            [
              (lib.getExe pkgs.xremap.niri)
              "--watch=config${lib.optionalString opts.watchDevices ",device"}"
            ]
            ++ opts.devices
            ++ [
              # The checkout file itself, not a ~/.config symlink: xremap watches
              # the file's directory, and editors replace the file on save.
              "${config.dotfiles}/modules/features/desktop/xremap/config.yml"
            ]
          );
          Restart = "on-failure";
          # Stay below systemd's start limit while waiting for Kanata.
          RestartSec = lib.mkIf (!opts.watchDevices) 3;
        };
        Install.WantedBy = [ "graphical-session.target" ];
      };
    in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      systemd.user.services.xremap = service {
        description = "built-in keyboard";
        devices = [ "--device=kanata" ];
        # With device watching, xremap starts without Kanata and keeps a USB
        # output even after Kanata appears. Let systemd retry instead.
        watchDevices = false;
      };
      systemd.user.services.xremap-external = service {
        description = "external keyboards";
        watchDevices = true;
        devices = [
          # kanata owns the built-in keyboard (kanata feature); xremap only
          # skips it while kanata holds the grab, so make that permanent.
          "--ignore=AT Translated Set 2 keyboard"
          "--ignore=kanata"
          # The other instance's virtual keyboard (names contain "xremap").
          "--ignore=xremap"
        ];
      };
    };
}
