{ config, ... }:
let
  inherit (config.flake.modules.nixos) system-sops;
in
{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    {
      imports = [ system-sops ];

      options.settings.containers.ingress.domain = lib.mkOption {
        type = lib.types.str;
        description = "Base DNS domain for the LAN reverse proxy.";
      };

      config = {
        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        sops.secrets.cloudflare_dns.sopsFile = secretFiles.containers;

        sops.templates."acme-cloudflare.env" = {
          owner = "acme";
          content = ''
            CLOUDFLARE_DNS_API_TOKEN=${config.sops.placeholder."cloudflare_dns"}
          '';
        };

        security.acme = {
          acceptTerms = true;
          defaults.email = config.settings.user.email;

          certs."${config.settings.containers.ingress.domain}" = {
            domain = "*.lan.${config.settings.containers.ingress.domain}";
            dnsProvider = "cloudflare"; # check Lego docs for your provider code

            # path to a file containing your API token
            environmentFile = config.sops.templates."acme-cloudflare.env".path;

            group = "nginx";
          };
        };

        services.nginx = {
          enable = true;
          recommendedProxySettings = true;
          recommendedTlsSettings = true;
          recommendedOptimisation = true;
          appendHttpConfig = ''
            proxy_headers_hash_max_size 1024;
            proxy_headers_hash_bucket_size 128;
          '';
        };

        users.users.nginx.extraGroups = [ "acme" ];
      };
    };
}
