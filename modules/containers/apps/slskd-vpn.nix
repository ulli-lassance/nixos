{
  flake.modules.nixos.containers = { config, secretFiles, ... }: {
    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/slskd-vpn 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/slskd-gluetun 0755 ${config.settings.user.username} users -"
    ];

    sops.secrets.slskd_protonvpn_wg_key.sopsFile = secretFiles.containers;
    sops.secrets."gluetun_apikey/slskd" = {
      sopsFile = secretFiles.containers;
      restartUnits = [ "podman-slskd-gluetun.service" ];
    };

    sops.templates."slskd-gluetun-wg-key.env" = {
      owner = config.settings.user.username;
      content = ''
        WIREGUARD_PRIVATE_KEY=${config.sops.placeholder.slskd_protonvpn_wg_key}
        HTTP_CONTROL_SERVER_AUTH_DEFAULT_ROLE={"auth":"apikey","apikey":"${
          config.sops.placeholder."gluetun_apikey/slskd"
        }"}
      '';
    };

    sops.templates."slskd-vpn.env".content = ''
      SLSKD_VPN_GLUETUN_API_KEY=${config.sops.placeholder."gluetun_apikey/slskd"}
    '';

    virtualisation.oci-containers.containers = {
      slskd-gluetun = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/qmcgaw/gluetun:latest";

        ports = [
          "127.0.0.1:5030:5030"
          "127.0.0.1:8002:8000" # http control server
        ];

        environmentFiles = [
          config.sops.templates."slskd-gluetun-wg-key.env".path
        ];

        environment = {
          VPN_SERVICE_PROVIDER = "protonvpn";
          VPN_TYPE = "wireguard";
          SERVER_COUNTRIES = "Uruguay,Brazil,Argentina,Paraguay";
          PORT_FORWARD_ONLY = "on";
          VPN_PORT_FORWARDING = "on";
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/slskd-gluetun:/gluetun"
        ];

        capabilities = {
          NET_ADMIN = true;
          NET_RAW = true;
        };
        networks = [ "arr-net" ];
        extraOptions = [ "--device=/dev/net/tun:/dev/net/tun" ];
      };

      slskd-vpn = {
        autoStart = true;
        dependsOn = [ "slskd-gluetun" ];
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/slskd/slskd:latest";

        environmentFiles = [ config.sops.templates."slskd-vpn.env".path ];

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          SLSKD_REMOTE_CONFIGURATION = "true";
          SLSKD_DOWNLOADS_DIR = "/data/soulseek/complete";
          SLSKD_INCOMPLETE_DIR = "/data/soulseek/incomplete";
          SLSKD_SHARED_DIR = "/data/media/music";

          SLSKD_VPN = "true";
          SLSKD_VPN_PORT_FORWARDING = "true";
          SLSKD_VPN_GLUETUN_URL = "http://localhost:8000";
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/slskd-vpn:/app"
          "${config.settings.containers.dataDirectory}/soulseek:/data/soulseek"
          "${config.settings.containers.dataDirectory}/media/music:/data/media/music:ro"
        ];

        networks = [ "container:slskd-gluetun" ];
      };
    };

    systemd.services."podman-slskd-gluetun" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
      partOf = [ "podman-slskd-vpn.service" ];
    };

    systemd.services."podman-slskd-vpn" = {
      after = [ "podman-slskd-gluetun.service" ];
      bindsTo = [ "podman-slskd-gluetun.service" ];
      partOf = [ "podman-slskd-gluetun.service" ];
    };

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
