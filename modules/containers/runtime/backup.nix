{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.settings.containers) backup volumeDirectory;
      containerUnits = lib.mapAttrsToList (
        _: container: "${container.serviceName}.service"
      ) config.virtualisation.oci-containers.containers;
    in
    {
      options.settings.containers.backup = {
        destination = lib.mkOption {
          type = lib.types.path;
          description = "Host directory where volumeDirectory is mirrored at boot. The backup must succeed before containers can start.";
        };

        keepPruned = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Delete files from the backup that no longer exist in the container volume directory.";
        };
      };

      config = {
        systemd.services.container-volume-backup = {
          description = "container volumes backup service";

          after = [ "local-fs.target" ];

          # Podman's API service does not start containers. Gate every actual
          # container unit, including ones added to the configuration in the future.
          before = containerUnits;
          requiredBy = containerUnits;

          # Explicitly require the backup disk even when its mount uses "nofail".
          unitConfig.RequiresMountsFor = map toString [
            volumeDirectory
            backup.destination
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

            if [ ! -d ${lib.escapeShellArg (toString volumeDirectory)} ]; then
              echo "error: container backup source does not exist" >&2
              exit 1
            fi

            mkdir -p ${lib.escapeShellArg (toString backup.destination)}

            # Run rsync
            # -a: archive (preserve all permissions/times)
            # -h: human readable
            # --stats: print transfer stats to log
            rsync -ah --stats ${lib.optionalString backup.keepPruned "--delete"} -- \
              ${lib.escapeShellArg "${volumeDirectory}/"} ${lib.escapeShellArg "${backup.destination}/"}

            echo "backup completed."
          '';
        };
      };
    };
}
