{
  flake.modules.nixos.containers = { lib, ... }: {
    options.settings.containers = {
      volumeDirectory = lib.mkOption {
        type = lib.types.path;
        default = "/var/lib/containerVolumes";
        description = "Root directory for persistent container volumes.";
      };

      cacheDirectory = lib.mkOption {
        type = lib.types.path;
        default = "/var/cache/containerCache";
        description = "Root directory for container caches.";
      };

      dataDirectory = lib.mkOption {
        type = lib.types.path;
        default = "/var/lib/containerData";
        description = "Root directory for shared media and downloads.";
      };

      renderDevice = lib.mkOption {
        type = lib.types.nullOr lib.types.path;
        default = null;
        description = "Optional DRI directory for Jellyfin and Immich.";
      };
    };

    config = {
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
        autoPrune = {
          enable = true;
          flags = [ "--all" ];
          dates = "weekly";
        };

        dockerSocket.enable = true;
      };

      users.groups.podman.gid = 990;
      virtualisation.oci-containers.backend = "podman";
      systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
    };
  };
}
