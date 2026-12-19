{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    {
      options.settings.containers.ddnsUpdater.zoneId = lib.mkOption {
        type = lib.types.str;
        description = "Cloudflare zone ID for the VPN DNS record.";
      };

      config = {
        systemd.tmpfiles.rules = [
          "d ${config.settings.containers.volumeDirectory}/ddns-updater 0755 ${config.settings.user.username} users -"
          "d ${config.settings.containers.volumeDirectory}/ddns-updater/data 0755 ${config.settings.user.username} users -"
        ];

        sops.secrets.cloudflare_dns.sopsFile = secretFiles.containers;

        sops.templates."ddns-updater.env" = {
          owner = config.settings.user.username;
          content =
            let
              configObject = {
                settings = [
                  {
                    provider = "cloudflare";
                    zone_identifier = config.settings.containers.ddnsUpdater.zoneId;
                    domain = "vpn.${config.settings.containers.ingress.domain}";
                    ttl = 600;
                    token = config.sops.placeholder."cloudflare_dns";
                    ip_version = "ipv4";
                    ipv6_suffix = "";
                  }
                ];
              };
            in
            "CONFIG=${builtins.toJSON configObject}";
        };

        virtualisation.oci-containers.containers."ddns-updater" = {
          autoStart = true;
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          image = "docker.io/qmcgaw/ddns-updater";

          volumes = [
            "${config.settings.containers.volumeDirectory}/ddns-updater/data:/updater/data"
          ];

          networks = [ "bridge" ];
          ports = [ "127.0.0.1:8000:8000" ];

          environmentFiles = [ config.sops.templates."ddns-updater.env".path ];
        };

        services.nginx.virtualHosts."ddns.lan.${config.settings.containers.ingress.domain}" = {
          useACMEHost = config.settings.containers.ingress.domain;
          forceSSL = true;
          locations."/" = {
            proxyPass = "http://127.0.0.1:8000";
          };
        };
      };
    };
}
