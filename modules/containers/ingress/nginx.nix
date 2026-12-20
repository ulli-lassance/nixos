{ config, ... }:
let
  inherit (config.flake.modules.nixos) base-sops;
in
{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.containers.ingress) domain;
      cert = config.security.acme.certs.${domain};
      # Match the NixOS ACME account unit name and key lookup when email is null.
      accountId = "noemail@example.com";
      accountHash = lib.substring 0 20 (
        builtins.hashString "sha256" "${cert.server} ${cert.accountKeyType} ${accountId}"
      );
      acmeEnv = config.sops.templates."acme-cloudflare.env".path;
    in
    {
      imports = [ base-sops ];

      options.settings.containers.ingress.domain = lib.mkOption {
        type = lib.types.str;
        description = "Base DNS domain for the LAN reverse proxy.";
      };

      config = {
        networking.firewall.allowedTCPPorts = [
          80
          443
        ];

        sops.secrets = {
          cloudflare_dns.sopsFile = secretFiles.containers;
          acme_email.sopsFile = secretFiles.containers;
        };

        sops.templates."acme-cloudflare.env" = {
          owner = "acme";
          content = ''
            CLOUDFLARE_DNS_API_TOKEN=${config.sops.placeholder."cloudflare_dns"}
            LEGO_EMAIL=${config.sops.placeholder.acme_email}
            LEGO_ACCOUNT_ID=${accountId}
          '';
        };

        # The cert's environmentFile is only loaded by the order/renew service.
        systemd.services."acme-account-${accountHash}".serviceConfig.EnvironmentFile = acmeEnv;

        security.acme = {
          acceptTerms = true;

          certs.${domain} = {
            domain = "*.lan.${domain}";
            email = null;
            dnsProvider = "cloudflare"; # check Lego docs for your provider code

            environmentFile = acmeEnv;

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
