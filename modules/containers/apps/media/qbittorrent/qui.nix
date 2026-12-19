{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/qui 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/qui/config 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      qui = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "ghcr.io/autobrr/qui:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/qui/config:/config"
          "${config.settings.containers.dataDirectory}/torrents:/data/torrents"
        ];
        ports = [
          "127.0.0.1:7476:7476"
        ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-qui" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."qui.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:7476";
        proxyWebsockets = true;
      };
    };
  };
}
