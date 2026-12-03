{ config, lib, ... }:

let
  xlib = import ../lib/modules.nix { inherit lib; };
  inherit (xlib)
    mkIfElse
    mkElse
    ;
  inherit (lib)
    mkMerge
    mkIf
    ;
  cfg = config.services.flatpak;
  applyServiceConfig =
    other:
    mkMerge [
      {
        Unit = rec {
          Wants = [
            # if you have such target in your config
            "network-online.target"
          ];
          After = Wants;
          ConditionPathIsReadWrite = [ cfg.internal.targetDir ];
          RequiresMountsFor = [ cfg.internal.targetDir ];
          Description = "Manage flatpaks";
          StartLimitIntervalSec = 60;
          StartLimitBurst = 3;
        };
        Service = {
          Type = "oneshot";
          SyslogIdentifier = "manage-flatpaks";
          ExecPaths = [
            "%t"
            "/nix/store"
            cfg.internal.targetDir
          ];
          ReadWritePaths = [
            cfg.internal.targetDir
            "%t"
          ];
          ProtectHome = "read-only";
          ProtectSystem = "strict";
          Restart = "on-failure";
          NoExecPaths = [ "/" ];
          PrivateTmp = true;
        };
      }
      other
    ];
in

{
  config.systemd.user = mkIf cfg.enable {
    tmpfiles.rules = [
      "d ${cfg.internal.targetDir}"
    ];
    services."manage-flatpaks-activation" = applyServiceConfig {
      Service.ExecStart = config.services.flatpak.internal.mainScript.activation;
      # Note: systemd automatically orders units BEFORE their WantedBy=
      # Override this here...
      Unit.After = mkIfElse cfg.runWithoutGui [ "default.target" ] [ "graphical-session.target" ];
      Install.WantedBy = mkIfElse cfg.runWithoutGui [ "default.target" ] [ "graphical-session.target" ];
    };
    services."manage-flatpaks-auto" = applyServiceConfig {
      Service.ExecStart = config.services.flatpak.internal.mainScript.auto;
      Unit.After = [ "manage-flatpaks-activation.service" ];
      Unit.Requisite = mkElse cfg.runWithoutGui [
        "graphical-session.target"
      ];
    };
    timers."manage-flatpaks-auto" = {
      Timer = {
        OnCalendar = cfg.onCalendar;
        Persistent = true;
      };
    };
  };
}
