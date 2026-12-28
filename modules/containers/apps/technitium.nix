{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      ...
    }:
    let
      inherit (config.settings.containers) volumeDirectory;
      inherit (config.settings.containers.ingress) domain;
      inherit (config.settings.containers.technitium) listenAddresses;
      cert = config.security.acme.certs.${domain};
      hostName = "technitium.lan.${domain}";
      configDir = "${volumeDirectory}/technitium/config";
      web = "127.0.0.1:5380";
      doh = "127.0.0.1:8053";
      dot = "127.0.0.1:8853";
    in
    {
      options.settings.containers.technitium.listenAddresses = lib.mkOption {
        type = lib.types.nonEmptyListOf lib.types.nonEmptyStr;
        description = "Host addresses for plain DNS (TCP/UDP 53) and DNS-over-TLS (TCP 853).";
      };

      config = {
        systemd.tmpfiles.rules = [
          "d ${volumeDirectory}/technitium 0755 ${config.settings.user.username} users -"
          "d ${configDir} 0755 ${config.settings.user.username} users -"
        ];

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
            ]) listenAddresses
            ++ [
              "${web}:5380/tcp"
              "${doh}:80/tcp"
              "${dot}:53/tcp"
            ];

          volumes = [ "${configDir}:/etc/dns" ];

          environment = {
            TZ = config.time.timeZone;
            # Technitium reads DNS_SERVER_* only when initializing an empty config.
            DNS_SERVER_DOMAIN = hostName;
            DNS_SERVER_OPTIONAL_PROTOCOL_DNS_OVER_HTTP = "true";
            DNS_SERVER_FORWARDER_PROTOCOL = "Https";
            DNS_SERVER_FORWARDERS = "https://1.1.1.1/dns-query,https://1.0.0.1/dns-query";
          };
        };

        networking.firewall.allowedTCPPorts = [
          53
          853
        ];
        networking.firewall.allowedUDPPorts = [ 53 ];

        # DoT carries ordinary DNS-over-TCP inside TLS.
        services.nginx.streamConfig = ''
          server {
            ${lib.concatMapStringsSep "\n  " (address: "listen ${address}:853 ssl;") listenAddresses}
            ssl_certificate ${cert.directory}/fullchain.pem;
            ssl_certificate_key ${cert.directory}/key.pem;
            ssl_protocols TLSv1.2 TLSv1.3;
            proxy_pass ${dot};
          }
        '';

        services.nginx.virtualHosts.${hostName} = {
          useACMEHost = domain;
          forceSSL = true;
          http2 = true;

          locations."= /dns-query" = {
            proxyPass = "http://${doh}";
            extraConfig = "proxy_http_version 1.1;";
          };

          locations."/" = {
            proxyPass = "http://${web}";
            proxyWebsockets = true;
          };
        };
      };
    };
}
