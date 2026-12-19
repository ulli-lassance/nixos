{
  flake.modules.nixos.containers =
    { config, ... }:
    let
      webPort = "8081";
      peerPort = 50413;
      peerPortString = toString peerPort;
    in
    {
      systemd.tmpfiles.rules = [
        "d ${config.settings.containers.volumeDirectory}/qbittorrent 0755 ${config.settings.user.username} users -"
        "d ${config.settings.containers.volumeDirectory}/qbittorrent/config 0755 ${config.settings.user.username} users -"
      ];

      virtualisation.oci-containers.containers = {
        qbittorrent = {
          autoStart = true;
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          image = "lscr.io/linuxserver/qbittorrent:latest";

          environment = {
            PUID = toString config.users.users.${config.settings.user.username}.uid;
            PGID = toString config.ids.gids.users;
            WEBUI_PORT = webPort;
            TORRENTING_PORT = peerPortString;
            TZ = config.time.timeZone;
          };
          volumes = [
            "${config.settings.containers.volumeDirectory}/qbittorrent/config:/config"
            "${config.settings.containers.dataDirectory}/torrents:/data/torrents"
          ];
          ports = [
            "127.0.0.1:${webPort}:${webPort}"
            "${peerPortString}:${peerPortString}"
            "${peerPortString}:${peerPortString}/udp"
          ];

          networks = [ "arr-net" ];
        };
      };

      systemd.services."podman-qbittorrent" = {
        after = [ "podman-network-arr-net.service" ];
        requires = [ "podman-network-arr-net.service" ];
      };

      networking.firewall.allowedTCPPorts = [ peerPort ];
      networking.firewall.allowedUDPPorts = [ peerPort ];

      services.nginx.virtualHosts."qbit.lan.${config.settings.containers.ingress.domain}" = {
        useACMEHost = config.settings.containers.ingress.domain;
        forceSSL = true;
        locations."/" = {
          proxyPass = "http://127.0.0.1:${webPort}";
          proxyWebsockets = true;
          extraConfig = ''
            proxy_set_header Referer "";
            proxy_set_header Origin "";
          '';
        };
      };
    };
}
