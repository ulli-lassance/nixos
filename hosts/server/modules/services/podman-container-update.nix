{
  pkgs,
  config,
  lib,
  ...
}:
let
  username = config.settings.user.username;
  userUnit = "user@${toString config.users.users.${username}.uid}.service";
  containers = lib.filterAttrs (
    _: container:
    config.virtualisation.oci-containers.backend == "podman"
    && container.podman.user == username
    && (container.labels."io.containers.autoupdate" or "") == "registry"
  ) config.virtualisation.oci-containers.containers;
  containerUnits = lib.mapAttrsToList (_: container: "${container.serviceName}.service") containers;
in
{
  users.users."${username}".linger = true;

  systemd.timers."podman-auto-update" = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };

  systemd.services."podman-auto-update" = {
    description = "podman auto-update for rootless nixos containers";
    after = [ userUnit ] ++ containerUnits;
    requires = [ userUnit ];

    serviceConfig = {
      Type = "oneshot";
    };

    path = [
      pkgs.sudo
      config.virtualisation.podman.package
      pkgs.systemd
      pkgs.coreutils
    ];

    script = ''
      set -euo pipefail

      echo "starting rootless container update check..."

      CONTAINER_USER=${lib.escapeShellArg username}
      USER_UID=$(id -u "$CONTAINER_USER")
      RUNTIME_DIR="/run/user/$USER_UID"

      if [ ! -d "$RUNTIME_DIR" ]; then
        echo "error: $RUNTIME_DIR does not exist. Is linger enabled?"
        exit 1
      fi

      PODMAN=(sudo -u "$CONTAINER_USER" env \
        ${lib.escapeShellArg "HOME=${config.settings.user.home}"} \
        "XDG_RUNTIME_DIR=$RUNTIME_DIR" podman)

      # Use the configured image references and service names, not a potentially
      # stale image name reported by an existing container.
      CONTAINERS=(
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            name: container: lib.escapeShellArg "${name} ${container.image} ${container.serviceName}.service"
          ) containers
        )}
      )

      declare -A IMAGE_IDS=()
      FAILURES=0
      UPDATED=0

      for line in "''${CONTAINERS[@]}"; do
        read -r NAME IMAGE UNIT <<< "$line"

        # Never start a service that the administrator has stopped.
        if ! systemctl is-active --quiet "$UNIT"; then
          echo "skipping inactive service $UNIT"
          continue
        fi

        echo "checking updates for $NAME ($IMAGE)..."

        # Pull each shared image once, but compare it with every container.
        if [ -z "''${IMAGE_IDS[$IMAGE]:-}" ]; then
          if ! "''${PODMAN[@]}" pull --quiet "$IMAGE"; then
            echo "error: could not pull $IMAGE" >&2
            IMAGE_IDS["$IMAGE"]="failed"
          elif ! TARGET_IMAGE=$("''${PODMAN[@]}" image inspect "$IMAGE" --format '{{.Id}}'); then
            echo "error: could not inspect pulled image $IMAGE" >&2
            IMAGE_IDS["$IMAGE"]="failed"
          elif [ -z "$TARGET_IMAGE" ]; then
            echo "error: empty image ID for $IMAGE" >&2
            IMAGE_IDS["$IMAGE"]="failed"
          else
            IMAGE_IDS["$IMAGE"]="$TARGET_IMAGE"
          fi
        fi

        TARGET_IMAGE="''${IMAGE_IDS[$IMAGE]}"
        if [ "$TARGET_IMAGE" = "failed" ]; then
          FAILURES=$((FAILURES + 1))
          continue
        fi

        # A pull can take a while; respect services stopped in the meantime.
        if ! systemctl is-active --quiet "$UNIT"; then
          echo "skipping service $UNIT stopped during the update check"
          continue
        fi

        if ! STATE=$("''${PODMAN[@]}" container inspect "$NAME" --format '{{.Image}} {{.State.Running}}'); then
          echo "error: could not inspect container $NAME" >&2
          FAILURES=$((FAILURES + 1))
          continue
        fi
        read -r CURRENT_IMAGE RUNNING <<< "$STATE"

        if [ "$RUNNING" != "true" ]; then
          echo "error: $NAME is not running despite its active service" >&2
          FAILURES=$((FAILURES + 1))
          continue
        fi

        if [ "''${CURRENT_IMAGE#sha256:}" = "''${TARGET_IMAGE#sha256:}" ]; then
          echo "$NAME is up to date."
          continue
        fi

        echo "updating $NAME by restarting $UNIT..."
        if ! systemctl restart "$UNIT"; then
          echo "error: could not restart $UNIT" >&2
          FAILURES=$((FAILURES + 1))
          continue
        fi

        # Verify deployment, not just download. This is a running/image check,
        # not a substitute for application-specific health checks.
        if ! STATE=$("''${PODMAN[@]}" container inspect "$NAME" --format '{{.Image}} {{.State.Running}}'); then
          echo "error: could not inspect $NAME after restarting" >&2
          FAILURES=$((FAILURES + 1))
          continue
        fi
        read -r CURRENT_IMAGE RUNNING <<< "$STATE"

        if [ "$RUNNING" != "true" ] \
          || [ "''${CURRENT_IMAGE#sha256:}" != "''${TARGET_IMAGE#sha256:}" ] \
          || ! systemctl is-active --quiet "$UNIT"; then
          echo "error: $NAME did not start with the expected image" >&2
          FAILURES=$((FAILURES + 1))
          continue
        fi

        UPDATED=$((UPDATED + 1))
        echo "updated $NAME successfully."
      done

      # Keep previous images available for recovery instead of pruning them
      # immediately after deployment. Database migrations are not rolled back.
      echo "update process complete: $UPDATED updated, $FAILURES failed."

      if [ "$FAILURES" -ne 0 ]; then
        exit 1
      fi
    '';
  };
}
