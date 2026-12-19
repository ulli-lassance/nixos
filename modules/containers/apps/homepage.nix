{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/homepage 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/homepage/config 0755 ${config.settings.user.username} - -"
    ];

    virtualisation.oci-containers.containers = {
      homepage = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };

        image = "ghcr.io/gethomepage/homepage:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.users.groups.podman.gid;
          TZ = config.time.timeZone;
          PORT = "8082";

          HOMEPAGE_ALLOWED_HOSTS = "homepage.lan.${config.settings.containers.ingress.domain},homepage.${config.settings.containers.ingress.domain},127.0.0.1,localhost";
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/homepage/config:/app/config"
          "/run/podman/podman.sock:/var/run/docker.sock:ro"
        ];

        # ports = [
        #   "127.0.0.1:8082:8082"
        # ];

        networks = [ "host" ];

      };
    };

    systemd.services."podman-homepage" = {
      after = [ "podman.socket" ];
      requires = [ "podman.socket" ];
    };

    services.nginx.virtualHosts."homepage.lan.${config.settings.containers.ingress.domain}" = {
      serverAliases = [ "homepage.${config.settings.containers.ingress.domain}" ];

      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;

      locations."/" = {
        proxyPass = "http://127.0.0.1:8082";
        proxyWebsockets = true;
      };
    };
  };
}
