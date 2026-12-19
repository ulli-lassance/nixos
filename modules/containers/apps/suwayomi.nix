{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/suwayomi 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/suwayomi/data 0755 ${config.settings.user.username} users -"

      "d ${config.settings.containers.cacheDirectory}/suwayomi 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/suwayomi/cache 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      suwayomi = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "ghcr.io/suwayomi/suwayomi-server:preview";

        environment = {
          "TZ" = "Etc/UTC";
          "DOWNLOAD_AS_CBZ" = "true";
          "FLARESOLVERR_ENABLED" = "true";
          "FLARESOLVERR_URL" = "http://flaresolverr:8191";
        };

        volumes = [
          "${config.settings.containers.dataDirectory}/media/manga:/home/suwayomi/.local/share/Tachidesk/downloads"
          "${config.settings.containers.volumeDirectory}/suwayomi/data:/home/suwayomi/.local/share/Tachidesk"
          "${config.settings.containers.cacheDirectory}/suwayomi/cache:/home/suwayomi/.local/share/Tachidesk/cache"
        ];

        ports = [
          "127.0.0.1:4567:4567"
        ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-suwayomi" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."suwayomi.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:4567";
        proxyWebsockets = true;
      };
    };
  };
}
