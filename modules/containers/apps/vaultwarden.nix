{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/vaultwarden 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/vaultwarden/data 0755 ${config.settings.user.username} users -"

      "d ${config.settings.containers.cacheDirectory}/vaultwarden 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/vaultwarden/icon_cache 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.cacheDirectory}/vaultwarden/tmp 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      vaultwarden = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/vaultwarden/server:latest";

        user = "${
          toString config.users.users.${config.settings.user.username}.uid
        }:${toString config.ids.gids.users}";

        environment = {
          ROCKET_PORT = "1984";
        };
        volumes = [
          "${config.settings.containers.volumeDirectory}/vaultwarden/data:/data"
          "${config.settings.containers.cacheDirectory}/vaultwarden/icon_cache:/data/icon_cache"
          "${config.settings.containers.cacheDirectory}/vaultwarden/tmp:/data/tmp"
        ];

        ports = [ "127.0.0.1:1984:1984" ];
      };
    };

    services.nginx.virtualHosts."vault.lan.${config.settings.containers.ingress.domain}" = {
      serverAliases = [ "vault.${config.settings.containers.ingress.domain}" ];

      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:1984";
        proxyWebsockets = true;
        extraConfig = ''
          client_max_body_size 525M;
        '';
      };
    };
  };
}
