{ inputs, ... }:
{
  # OpenLogi's own update feed: version, URL and sha256 of each signed build.
  # `nix flake update` refreshes it alongside nixpkgs.
  flake-file.inputs.openlogi-feed = {
    url = "https://updates.openlogi.org/channels/stable/latest.json";
    flake = false;
  };

  features.logitech = {
    # Upstream's signed, notarized app instead of nixpkgs' darwin build: an
    # ad-hoc signature changes every build and TCC would drop the agent's
    # Accessibility grant on each update.
    darwin =
      { lib, pkgs, ... }:
      let
        feed = lib.importJSON inputs.openlogi-feed;
        arch = if pkgs.stdenv.hostPlatform.isAarch64 then "arm64" else "x86_64";
        asset = lib.findFirst (
          a: a.os == "macos" && a.arch == arch
        ) (throw "OpenLogi feed has no macOS ${arch} build") feed.assets;
        openlogi = pkgs.stdenvNoCC.mkDerivation {
          pname = "openlogi";
          inherit (feed) version;
          src = pkgs.fetchurl { inherit (asset) url sha256; };
          nativeBuildInputs = [ pkgs._7zz ];
          unpackPhase = ''7zz x -snld "$src" OpenLogi/OpenLogi.app >/dev/null'';
          installPhase = ''
            mkdir -p $out/Applications $out/bin
            mv OpenLogi/OpenLogi.app $out/Applications/
            ln -s $out/Applications/OpenLogi.app/Contents/MacOS/openlogi $out/bin/openlogi
          '';
          # Fixup would rewrite files inside the signed bundle.
          dontFixup = true;
        };
      in
      {
        environment.systemPackages = [ openlogi ];
        # Natural scrolling for the trackpad; invert_scroll below assumes it
        # and reverses the mouse back to traditional. macOS applies a change
        # after logout or a toggle in System Settings.
        system.defaults.NSGlobalDomain."com.apple.swipescrolldirection" = true;
        warnings = lib.optional (feed.version != pkgs.openlogi.version) ''
          OpenLogi on macOS is ${feed.version} (upstream feed) but nixpkgs, which NixOS uses, has ${pkgs.openlogi.version}.
        '';
      };

    nixos =
      { config, lib, ... }:
      {
        programs.openlogi.enable = true;
        # nixpkgs' module installs the package and udev rules but never starts
        # the agent, and the packaged unit sits in share/, which
        # systemd.packages doesn't read.
        systemd.user.services.openlogi-agent = {
          description = "OpenLogi background agent";
          wantedBy = [ "graphical-session.target" ];
          after = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          serviceConfig = {
            ExecStart = lib.getExe' config.programs.openlogi.package "openlogi-agent";
            Restart = "on-failure";
            RestartSec = 5;
          };
        };
      };

    # config.toml is a read-only store file: the GUI can't save changes
    # (it rolls them back and shows an error), so settings change here.
    homeManager =
      { pkgs, ... }:
      let
        capabilities = {
          backlight = false;
          buttons = true;
          dpi_gestures = true;
          easy_switch = true;
          fn_lock = false;
          haptic_feedback = false;
          haptic_panel = false;
          hires_wheel = true;
          lighting = false;
          os_layout = false;
          pointer = true;
          report_rate = false;
          scroll_inversion = true;
          thumbwheel = true;
          virtual_thumbwheel = false;
        };

        settings = {
          schema_version = 11;
          selected_device = "serial:2312ap01jmr8";
          keyboard = { };

          app_settings = {
            launch_at_login = !pkgs.stdenv.hostPlatform.isLinux;
            # TODO: Related: https://github.com/AprilNEA/OpenLogi/issues/2651
            capture_mouse_events = !pkgs.stdenv.hostPlatform.isDarwin;
            # Nix pins OpenLogi on both platforms; keep its updater off.
            check_for_updates = false;
            auto_install_updates = false;
            update_prompt_seen = true;
          };

          devices = {
            "serial:2312ap01jmr8" = {
              dpi = 2150;
              # The wheel scrolls traditionally while the trackpad keeps
              # Natural scrolling.
              invert_scroll = true;
              # With mouse capture off, macOS handles the wheel natively. High
              # resolution scrolls too fast, so report once per notch.
              ${if pkgs.stdenv.hostPlatform.isDarwin then "scroll_resolution" else null} = "low";
              # Smooth scrolling only takes effect with mouse capture on.
              # It keeps Ableton's knobs and zoom the right way: with the
              # native wheel inverted, Ableton undid Natural scrolling on top.
              smooth_wheel = pkgs.stdenv.hostPlatform.isDarwin;
              # Without momentum the smoothed wheel posts plain line ticks,
              # which skip macOS scroll acceleration and feel slow. Momentum
              # scrolls in pixels, with a tunable distance per notch (10-60).
              momentum_scrolling = {
                enabled = true;
                pixels_per_notch = 40;
              };
              # The button behind the wheel defaults to cycling dpi_presets, which
              # does nothing without presets; give it back its firmware job.
              bindings.DpiToggle = "ToggleSmartShift";
              bindings.GestureButton = {
                Up = "MissionControl";
                Down = "AppExpose";
                Left = "NextDesktop";
                Right = "PreviousDesktop";
                Click = "ShowDesktop";
              };
              # Any non-default (14) sensitivity makes OpenLogi capture the thumb
              # wheel and post it itself, the setup verified on macOS alongside
              # the smoothed main wheel. Linux stays native: niri scrolls it
              # naturally.
              thumbwheel_sensitivity = if pkgs.stdenv.hostPlatform.isDarwin then 15 else 14;
              smartshift = {
                auto_disengage = 12;
                mode = "ratchet";
                tunable_torque = 0;
              };

              # What the GUI caches on discovery. It only saves when this
              # differs, so declaring it verbatim keeps it from hitting the
              # read-only file. A device or transport not listed here (e.g.
              # the mouse over a receiver) will still try, and show the error.
              identity = {
                inherit capabilities;
                codename = "MX Master 3S";
                display_name = "MX Master 3S";
                kind = "mouse";
                model_info = {
                  entity_count = 3;
                  extended_model_id = 0;
                  model_ids = [
                    45108
                    0
                    0
                  ];
                  transports = {
                    bluetooth = false;
                    btle = true;
                    equad = false;
                    usb = false;
                  };
                  unit_id = [
                    0
                    0
                    0
                    0
                  ];
                };
              };
              links."direct:046d:b034" = { inherit capabilities; };
            };

            "camera:046d:094d:serial:2616apahp0q8" = {
              camera_profile = "default";
              camera_controls = {
                brightness = 128;
                contrast = 128;
                exposure = 156;
                exposure_auto = 1;
                low_light_compensation = 0;
                power_line_frequency = 2;
                saturation = 128;
                sharpness = 128;
                white_balance = 4000;
                white_balance_auto = 1;
              };
            };
          };
        };
      in
      {
        xdg.configFile."openlogi/config.toml" = {
          source = (pkgs.formats.toml { }).generate "openlogi-config.toml" settings;
          force = true;
          # The agent rereads config.toml only when it starts or the GUI opens.
          onChange =
            if pkgs.stdenv.hostPlatform.isDarwin then
              "/bin/launchctl kickstart -k gui/$(id -u)/org.openlogi.agent.service || true"
            else
              "${pkgs.systemd}/bin/systemctl --user try-restart openlogi-agent.service || true";
        };
      };
  };
}
