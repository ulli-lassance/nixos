{
  flake.modules.nixos.containers = { config, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/freshrss 0755 ${config.settings.user.username} users -"
      # Preserve the group and mode set by FreshRSS for its Apache workers.
      "d ${config.settings.containers.volumeDirectory}/freshrss/data - ${config.settings.user.username} - -"
      "d ${config.settings.containers.volumeDirectory}/freshrss/extensions - ${config.settings.user.username} - -"
    ];

    virtualisation.oci-containers.containers = {
      freshrss = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/freshrss/freshrss:latest";

        environment = {
          TZ = config.time.timeZone;
          CRON_MIN = "2,32";
          TRUSTED_PROXY = "127.0.0.1/8 172.16.0.0/12 192.168.0.0/16 10.0.0.0/8";
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/freshrss/data:/var/www/FreshRSS/data"
          "${config.settings.containers.volumeDirectory}/freshrss/extensions:/var/www/FreshRSS/extensions"
        ];

        ports = [ "127.0.0.1:8089:80" ];
      };
    };

    services.nginx.virtualHosts."freshrss.lan.${config.settings.containers.ingress.domain}" = {
      serverAliases = [ "freshrss.${config.settings.containers.ingress.domain}" ];

      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8089";
      };
    };
  };
}
