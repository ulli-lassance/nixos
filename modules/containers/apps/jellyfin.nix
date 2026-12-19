{
  flake.modules.nixos.containers =
    { config, lib, ... }:
    let
      inherit (config.settings.containers) ingress renderDevice;
      port = "8096";
    in
    {
      systemd.tmpfiles.rules = [
        "d ${config.settings.containers.volumeDirectory}/jellyfin 0755 ${config.settings.user.username} users -"
        "d ${config.settings.containers.volumeDirectory}/jellyfin/config 0755 ${config.settings.user.username} users -"

        "d ${config.settings.containers.cacheDirectory}/jellyfin 0755 ${config.settings.user.username} users -"
      ];

      virtualisation.oci-containers.containers = {
        jellyfin = {
          autoStart = true;
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          image = "docker.io/jellyfin/jellyfin";

          user = "${
            toString config.users.users.${config.settings.user.username}.uid
          }:${toString config.ids.gids.users}";

          volumes = [
            "${config.settings.containers.dataDirectory}/media:/data/media"
            "${config.settings.containers.volumeDirectory}/jellyfin/config:/config"
            "${config.settings.containers.cacheDirectory}/jellyfin:/cache"
          ];
          ports = [ "127.0.0.1:${port}:${port}" ];

          networks = [ "arr-net" ];
          extraOptions = lib.optionals (renderDevice != null) [
            "--device=${renderDevice}:/dev/dri"
            "--group-add=${toString config.ids.gids.render}"
          ];
        };
      };

      systemd.services."podman-jellyfin" = {
        after = [ "podman-network-arr-net.service" ];
        requires = [ "podman-network-arr-net.service" ];
      };

      services.nginx.virtualHosts."jellyfin.lan.${ingress.domain}" = {
        serverAliases = [ "jellyfin.${ingress.domain}" ];

        useACMEHost = ingress.domain;
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://127.0.0.1:${port}";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_buffering off;
            client_max_body_size 20M;
          '';
        };

        locations."/socket" = {
          proxyPass = "http://127.0.0.1:${port}";
          proxyWebsockets = true;
        };
      };
    };
}
