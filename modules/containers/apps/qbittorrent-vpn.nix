{
  flake.modules.nixos.containers = { config, secretFiles, ... }: {

    sops.secrets.qbit_protonvpn_wg_key.sopsFile = secretFiles.containers;
    sops.secrets."gluetun_apikey/qbit" = {
      sopsFile = secretFiles.containers;
      restartUnits = [ "podman-qbit-gluetun.service" ];
    };

    sops.templates."qbit-gluetun-wg-key.env" = {
      owner = config.settings.user.username;
      content = ''
        WIREGUARD_PRIVATE_KEY=${config.sops.placeholder.qbit_protonvpn_wg_key}
        HTTP_CONTROL_SERVER_AUTH_DEFAULT_ROLE={"auth":"apikey","apikey":"${
          config.sops.placeholder."gluetun_apikey/qbit"
        }"}
      '';
    };

    systemd.tmpfiles.rules = [
      "d ${config.settings.containers.volumeDirectory}/qbittorrent-vpn 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/qbittorrent-vpn/config 0755 ${config.settings.user.username} users -"
      "d ${config.settings.containers.volumeDirectory}/qbit-gluetun 0755 ${config.settings.user.username} users -"
    ];

    virtualisation.oci-containers.containers = {
      qbit-gluetun = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "docker.io/qmcgaw/gluetun:latest";

        ports = [
          "127.0.0.1:8080:8080" # webui
          "127.0.0.1:8001:8000" # http control server
        ];

        environmentFiles = [
          config.sops.templates."qbit-gluetun-wg-key.env".path
        ];

        environment = {
          VPN_SERVICE_PROVIDER = "protonvpn";
          VPN_TYPE = "wireguard";
          SERVER_COUNTRIES = "Uruguay,Brazil,Argentina,Paraguay";
          PORT_FORWARD_ONLY = "on";
          VPN_PORT_FORWARDING = "on";

          VPN_PORT_FORWARDING_UP_COMMAND = ''
            /bin/sh -c 'until wget -qO- http://127.0.0.1:8080/api/v2/app/version >/dev/null 2>&1; do sleep 2; done; wget -qO- --retry-connrefused --header="Referer: http://127.0.0.1:8080" --post-data "json={\"listen_port\":{{PORT}},\"current_network_interface\":\"{{VPN_INTERFACE}}\",\"random_port\":false,\"upnp\":false}" http://127.0.0.1:8080/api/v2/app/setPreferences'
          '';

          VPN_PORT_FORWARDING_DOWN_COMMAND = ''
            /bin/sh -c 'wget -qO- --retry-connrefused --header="Referer: http://127.0.0.1:8080" --post-data "json={\"listen_port\":0,\"current_network_interface\":\"lo\"}" http://127.0.0.1:8080/api/v2/app/setPreferences'
          '';
        };

        volumes = [
          "${config.settings.containers.volumeDirectory}/qbit-gluetun:/gluetun"
        ];

        capabilities = {
          NET_ADMIN = true;
          NET_RAW = true;
        };
        networks = [ "arr-net" ];
        extraOptions = [ "--device=/dev/net/tun:/dev/net/tun" ];
      };

      qbittorrent-vpn = {
        autoStart = true;
        dependsOn = [ "qbit-gluetun" ];
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "lscr.io/linuxserver/qbittorrent:latest";

        environment = {
          PUID = toString config.users.users.${config.settings.user.username}.uid;
          PGID = toString config.ids.gids.users;
          WEBUI_PORT = "8080";
          TORRENTING_PORT = "6881";
          TZ = config.time.timeZone;
        };
        volumes = [
          "${config.settings.containers.volumeDirectory}/qbittorrent-vpn/config:/config"
          "${config.settings.containers.dataDirectory}/torrents:/data/torrents"
        ];

        networks = [ "container:qbit-gluetun" ];
      };
    };

    systemd.services."podman-qbit-gluetun" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
      partOf = [ "podman-qbittorrent-vpn.service" ];
    };

    systemd.services."podman-qbittorrent-vpn" = {
      after = [
        "podman-network-arr-net.service"
        "podman-qbit-gluetun.service"
      ];
      requires = [ "podman-network-arr-net.service" ];
      bindsTo = [ "podman-qbit-gluetun.service" ];
      partOf = [ "podman-qbit-gluetun.service" ];
    };

    services.nginx.virtualHosts."qbit-vpn.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8080";
        proxyWebsockets = true;
        extraConfig = ''
          proxy_set_header Referer "";
          proxy_set_header Origin "";
        '';
      };
    };
  };
}
