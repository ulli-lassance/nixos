# Alternative to the selected VPN-backed slskd module.
{
  flake.modules.nixos.containers = { config, ... }: {

    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/slskd 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      slskd = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/slskd/slskd:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          SLSKD_REMOTE_CONFIGURATION = "true";
          SLSKD_DOWNLOADS_DIR = "/data/soulseek/complete";
          SLSKD_INCOMPLETE_DIR = "/data/soulseek/incomplete";
          SLSKD_SHARED_DIR = "/data/media/music";
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/slskd-vpn:/app"
          "${config.settings.containers.dataDirectory}/soulseek:/data/soulseek"
          "${config.settings.containers.dataDirectory}/media/music:/data/media/music:ro"
        ];

        ports = [
          "127.0.0.1:5030:5030"
          "50300:50300"
        ];

        networks = [ "arr-net" ];
      };
    };

    networking.firewall.allowedTCPPorts = [ 50300 ];
    networking.firewall.allowedUDPPorts = [ 50300 ];

    services.nginx.virtualHosts."slskd.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      extraConfig = ''
        client_max_body_size 0;
      '';

      locations."/" = {
        proxyPass = "http://127.0.0.1:5030";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_request_buffering off;
        '';
      };
    };
  };
}
