{
  flake.modules.nixos.containers = { config, ... }: {
    virtualisation.oci-containers.containers = {
      flaresolverr = {
        autoStart = true;
        labels = {
          "io.containers.autoupdate" = "registry";
        };
        image = "ghcr.io/flaresolverr/flaresolverr:latest";

        ports = [ "127.0.0.1:8191:8191" ];

        networks = [ "arr-net" ];
      };
    };

    systemd.services."podman-flaresolverr" = {
      after = [ "podman-network-arr-net.service" ];
      requires = [ "podman-network-arr-net.service" ];
    };

    services.nginx.virtualHosts."flaresolverr.lan.${config.settings.containers.ingress.domain}" = {
      useACMEHost = config.settings.containers.ingress.domain;
      forceSSL = true;
      locations."/" = {
        proxyPass = "http://127.0.0.1:8191";
      };
    };
  };
}
