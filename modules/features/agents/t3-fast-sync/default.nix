{
  features.t3-fast-sync.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      sync = pkgs.writeShellScript "t3-fast-sync" ''
        exec ${lib.getExe pkgs.python3} -I -B ${./sync.py} "$@"
      '';
      runtime = "${config.home.homeDirectory}/.t3/userdata/server-runtime.json";
    in
    {
      home.file.".local/bin/t3-fast-sync".source = sync;

      # The exit event can arrive before T3 releases its lock. Retry on a timer too.
      launchd.agents.t3-fast-sync = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        enable = true;
        config = {
          ProgramArguments = [
            "${sync}"
            "--auto"
          ];
          WatchPaths = [ runtime ];
          StartInterval = 900;
          RunAtLoad = true;
        };
      };

      systemd.user = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        services.t3-fast-sync = {
          Unit.Description = "Sync Pi Fast usage while T3 is offline";
          Service = {
            Type = "oneshot";
            ExecStart = "${sync} --auto";
          };
        };
        paths.t3-fast-sync = {
          Path.PathChanged = runtime;
          Install.WantedBy = [ "paths.target" ];
        };
        timers.t3-fast-sync = {
          Timer = {
            OnStartupSec = "1min";
            OnUnitInactiveSec = "15min";
          };
          Install.WantedBy = [ "timers.target" ];
        };
      };
    };
}
