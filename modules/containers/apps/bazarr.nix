{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/bazarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/bazarr/config 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/bazarr 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      bazarr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/bazarr:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          TZ = config.time.timeZone;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/bazarr/config:/config"
          "${config.settings.containers.cacheDirectory}/bazarr:/config/cache"
          "${config.settings.containers.dataDirectory}/media:/data/media"
        ];
        ports = [ "127.0.0.1:6767:6767" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-bazarr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."bazarr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:6767";
        proxyWebsockets = true;
      };
    };
  };
}
