{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/sonarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/sonarr/config 0755 ${config.settings.user.username} users -"

      "d ${config.settings.containers.cacheDirectory}/sonarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/sonarr/MediaCover 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      sonarr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/sonarr:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          TZ = config.time.timeZone;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/sonarr/config:/config"
          "${config.settings.containers.cacheDirectory}/sonarr/MediaCover:/config/MediaCover"
          "${config.settings.containers.dataDirectory}:/data"
        ];
        ports = [ "127.0.0.1:8989:8989" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-sonarr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."sonarr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8989";
        proxyWebsockets = true;
      };
    };
  };
}
