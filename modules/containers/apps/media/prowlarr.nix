{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/prowlarr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/prowlarr/config 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      prowlarr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/prowlarr:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          TZ = config.time.timeZone;
        };

        volumes = [ "${config.settings.containers.volumeDirectory}/prowlarr/config:/config" ];

        ports = [ "127.0.0.1:9696:9696" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-prowlarr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."prowlarr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:9696";
        proxyWebsockets = true;
      };
    };
  };
}
