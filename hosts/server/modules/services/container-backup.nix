{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  cfg = config.services.containerVolumeBackup;
  containerUnits = mapAttrsToList (
    _: container: "${container.serviceName}.service"
  ) config.virtualisation.oci-containers.containers;
in
{
  options.services.containerVolumeBackup = {
    enable = mkEnableOption "container volume rsync backup service";

    source = mkOption {
      type = types.path;
      default = config.settings.server.volumeDirectory;
      description = "the directory containing the container volumes to backup.";
    };

    destination = mkOption {
      type = types.path;
      description = "the destination directory.";
    };

    keepPruned = mkOption {
      type = types.bool;
      default = true;
      description = "whether to use --delete to mirror the source directory.";
    };
  };

  config = mkIf cfg.enable {
    systemd.services.container-volume-backup = {
      description = "container volumes backup service";

      after = [ "local-fs.target" ];

      # Podman's API service does not start containers. Gate every actual
      # container unit, including ones added to the configuration in the future.
      before = containerUnits;
      requiredBy = containerUnits;

      # Explicitly require the backup disk even when its mount uses "nofail".
      unitConfig.RequiresMountsFor = map toString [
        cfg.source
        cfg.destination
      ];

      wantedBy = [ "multi-user.target" ];

      path = [ pkgs.rsync ];

      restartIfChanged = false;

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;

        User = "root";
        TimeoutStartSec = "300";
      };

      script = ''
        set -euo pipefail

        echo "starting boot-time container backup..."

        if [ ! -d ${escapeShellArg (toString cfg.source)} ]; then
          echo "error: container backup source does not exist" >&2
          exit 1
        fi

        mkdir -p ${escapeShellArg (toString cfg.destination)}

        # Run rsync
        # -a: archive (preserve all permissions/times)
        # -h: human readable
        # --stats: print transfer stats to log
        rsync -ah --stats ${optionalString cfg.keepPruned "--delete"} -- \
          ${escapeShellArg "${cfg.source}/"} ${escapeShellArg "${cfg.destination}/"}

        echo "backup completed."
      '';
    };
  };
}
