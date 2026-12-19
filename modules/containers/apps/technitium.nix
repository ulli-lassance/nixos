{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      ...
    }:
    let
      webPort = "5380";
      dohPort = "8053";
    in
    {
      options.settings.containers.technitium.listenAddresses = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        description = "Host addresses on which to bind the DNS port.";
      };

      config = {
        systemd.tmpfiles.rules = [
          "d ${config.settings.containers.volumeDirectory}/technitium 0755 ${config.settings.user.username} users -"
          "d ${config.settings.containers.volumeDirectory}/technitium/config 0755 ${config.settings.user.username} users -"
        ];

        services.resolved.settings.Resolve.DNSStubListener = lib.mkForce "no";

        virtualisation.oci-containers.containers."technitium" = {
          autoStart = true;
          labels = {
            "io.containers.autoupdate" = "registry";
          };
          image = "docker.io/technitium/dns-server:latest";

          ports =
            lib.concatMap (address: [
              "${address}:53:53/tcp"
              "${address}:53:53/udp"
            ]) config.settings.containers.technitium.listenAddresses
            ++ [
              "127.0.0.1:${webPort}:${webPort}/tcp"
              "127.0.0.1:${dohPort}:80/tcp"
            ];

          volumes = [
            "${config.settings.containers.volumeDirectory}/technitium/config:/etc/dns"
          ];

          environment = {
            TZ = config.time.timeZone;
            DNS_SERVER_DOMAIN = "technitium-dns-server";
            DNS_SERVER_WEB_SERVICE_HTTP_PORT = webPort;
          };
        };

        networking.firewall.allowedTCPPorts = [ 53 ];
        networking.firewall.allowedUDPPorts = [ 53 ];

        services.nginx.virtualHosts."technitium.lan.${config.settings.containers.ingress.domain}" = {
          useACMEHost = config.settings.containers.ingress.domain;
          forceSSL = true;
          http2 = true;

          locations."/dns-query" = {
            proxyPass = "http://127.0.0.1:${dohPort}/dns-query";

            extraConfig = ''
              proxy_http_version 1.1;
              proxy_set_header X-Real-IP $remote_addr;
            '';
          };

          locations."/" = {
            proxyPass = "http://127.0.0.1:${webPort}";
            proxyWebsockets = true;
          };
        };
      };
    };
}
