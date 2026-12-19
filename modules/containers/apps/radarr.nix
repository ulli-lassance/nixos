{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/radarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/radarr/config 0755 ${config.settings.user.username} users -"

      "d ${config.settings.containers.cacheDirectory}/radarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/radarr/MediaCover 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      radarr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/radarr:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          TZ = config.time.timeZone;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/radarr/config:/config"
          "${config.settings.containers.cacheDirectory}/radarr/MediaCover:/config/MediaCover"
          "${config.settings.containers.dataDirectory}:/data"
        ];
        ports = [ "127.0.0.1:7878:7878" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-radarr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."radarr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:7878";
        proxyWebsockets = true;
      };
    };
  };
}
