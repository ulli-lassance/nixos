{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/autobrr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/autobrr/config 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      autobrr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "ghcr.io/autobrr/autobrr:latest";

        user = "${
          toString config.users.users.${config.settings.user.username}.uid
        }:${toString config.ids.gids.users}";

        volumes = [
          "${config.settings.containers.volumeDirectory}/autobrr/config:/config"
        ];
        ports = [
          "127.0.0.1:7474:7474"
        ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-autobrr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."autobrr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:7474";
        proxyWebsockets = true;
      };
    };
  };
}
