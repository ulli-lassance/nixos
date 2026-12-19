{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/lidarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/lidarr/config 0755 ${config.settings.user.username} users -"

      "d ${config.settings.containers.cacheDirectory}/lidarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/lidarr/MediaCover 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      lidarr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/lidarr:nightly";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          TZ = config.time.timeZone;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/lidarr/config:/config"
          "${config.settings.containers.cacheDirectory}/lidarr/MediaCover:/config/MediaCover"
          "${config.settings.containers.dataDirectory}:/data"
        ];
        ports = [ "127.0.0.1:8686:8686" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-lidarr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."lidarr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8686";
        proxyWebsockets = true;
      };
    };
  };
}
