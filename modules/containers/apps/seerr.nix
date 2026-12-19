{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/seerr 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/seerr/config 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      seerr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "ghcr.io/seerr-team/seerr:latest";

        environment = {
          LOG_LEVEL = "debug";
          TZ = config.time.timeZone;
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/seerr/config:/app/config"
        ];
        ports = [ "127.0.0.1:5055:5055" ];

        networks = [ "arr-net" ];
        extraOptions = [
          "--init"

          # healthcheck
          "--health-cmd=wget --no-verbose --tries=1 --spider http://localhost:5055/api/v1/settings/public || exit 1"
          "--health-start-period=20s"
          "--health-timeout=3s"
          "--health-interval=15s"
          "--health-retries=3"
        ];
      };
    };

    systemd.services."podman-seerr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."seerr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:5055";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_set_header Referer $http_referer;
          proxy_set_header X-Real-Port $remote_port;
          proxy_set_header X-Forwarded-Port $server_port;
          proxy_set_header X-Forwarded-Ssl on;
        '';
      };
    };
  };
}
