# xremap translates Mac shortcut habits into Linux ones (Super+C → Ctrl+C,
# skipping terminals) on Linux. By default one instance handles all keyboards.
#
# With Kanata, split the keyboards: xremap copies the bus of the first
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
      osConfig,
      pkgs,
      ...
    }:
    let
      kanata = osConfig.services.kanata;
      splitKeyboards = kanata.enable && kanata.keyboards ? internal;
      # The full build probes niri IPC before wlroots (Umbriel) at session
      # startup. With both installed, the active compositor decides.
      package =
        if osConfig.programs.niri.enable && !osConfig.programs.umbriel.enable then
          pkgs.xremap.niri
        else
          pkgs.xremap;

      service = opts: {
        Unit = {
          Description = "xremap: Mac-style shortcuts in Linux apps (${opts.description})";
          PartOf = [ "graphical-session.target" ];
          After = [ "graphical-session.target" ];
        };
        Service = {
          ExecStart = lib.escapeShellArgs (
            [
              (lib.getExe package)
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
        description = if splitKeyboards then "built-in keyboard" else "all keyboards";
        devices = lib.optional splitKeyboards "--device=kanata";
        # With device watching, xremap starts without Kanata and keeps a USB
        # output even after Kanata appears. Let systemd retry instead.
        watchDevices = !splitKeyboards;
      };
      systemd.user.services.xremap-external = lib.mkIf splitKeyboards (service {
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
      });
    };
}
