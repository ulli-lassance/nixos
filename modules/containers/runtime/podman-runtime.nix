{ config, ... }:
let
  inherit (config.flake.modules.nixos) podman;
in
{
  flake.modules.nixos.containers = { lib, ... }: {
    imports = [ podman ];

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
        type = lib.types.path;
        description = "Host DRI directory shared by Jellyfin and Immich. Immich uses it for Intel OpenVINO machine learning.";
      };
    };

    config.virtualisation.oci-containers.backend = "podman";
  };
}
