{
  config,
  lib,
  ...
}:
let
  wireguardAddress = lib.head config.networking.wg-quick.interfaces.wg0.address;
  wireguardIP = lib.head (lib.splitString "/" wireguardAddress);
in
{
  systemd.tmpfiles.rules = [
    "d ${config.settings.server.volumeDirectory}/technitium 0755 ${config.settings.user.username} users -"
    "d ${config.settings.server.volumeDirectory}/technitium/config 0755 ${config.settings.user.username} users -"
  ];

  services.resolved.settings.Resolve.DNSStubListener = lib.mkForce "no";

  virtualisation.oci-containers.containers."technitium" = {
    autoStart = true;
    labels = {
      "io.containers.autoupdate" = "registry";
    };
    image = "docker.io/technitium/dns-server:latest";

    ports = [
      "${config.settings.server.lanIP}:53:53/tcp"
      "${config.settings.server.lanIP}:53:53/udp"
      "${wireguardIP}:53:53/tcp"
      "${wireguardIP}:53:53/udp"
      "127.0.0.1:5380:5380/tcp"
      "127.0.0.1:8053:80/tcp"
    ];

    volumes = [
      "${config.settings.server.volumeDirectory}/technitium/config:/etc/dns"
    ];

    environment = {
      TZ = config.time.timeZone;
      DNS_SERVER_DOMAIN = "technitium-dns-server";
      DNS_SERVER_WEB_SERVICE_HTTP_PORT = "5380";

    };
  };

  systemd.services.podman-technitium = {
    wants = [ "wg-quick-wg0.service" ];
    after = [ "wg-quick-wg0.service" ];
  };

  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];

  services.nginx.virtualHosts."technitium.lan.${config.settings.server.domain}" = {
    useACMEHost = config.settings.server.domain;
    forceSSL = true;
    http2 = true;

    locations."/dns-query" = {
      proxyPass = "http://127.0.0.1:8053/dns-query";

      extraConfig = ''
        proxy_http_version 1.1;
        proxy_set_header X-Real-IP $remote_addr;
      '';
    };

    locations."/" = {
      proxyPass = "http://127.0.0.1:5380";
      proxyWebsockets = true;
    };
  };
}
