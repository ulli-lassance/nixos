{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.containers.ingress) domain tunnelId;
      # Only these apps are public. The remaining Nginx routes are LAN-only.
      publicApps = [
        "immich"
        "jellyfin"
        "navidrome"
        "radicale"
        "vault"
      ];
      route =
        name:
        lib.nameValuePair "${name}.${domain}" {
          service = "https://127.0.0.1:443";
          originRequest = {
            originServerName = "${name}.lan.${domain}";
            noTLSVerify = true;
          };
        };
    in
    {
      options.settings.containers.ingress.tunnelId = lib.mkOption {
        type = lib.types.str;
        description = "Cloudflare tunnel ID for the public app routes.";
      };

      config = {
        users.users.cloudflared = {
          group = "cloudflared";
          isSystemUser = true;
        };
        users.groups.cloudflared = { };

        sops.secrets.cloudflared_credentials = {
          sopsFile = secretFiles.containers;
          owner = "cloudflared";
          group = "cloudflared";
          mode = "0440";
        };

        services.cloudflared = {
          enable = true;
          tunnels.${tunnelId} = {
            credentialsFile = config.sops.secrets.cloudflared_credentials.path;
            default = "http_status:404";
            ingress = builtins.listToAttrs (map route publicApps);
          };
        };
      };
    };
}
