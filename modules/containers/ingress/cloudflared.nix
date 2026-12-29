{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.containers.ingress) domain publicApps tunnelId;
      originHost = name: "${name}.lan.${domain}";
      route =
        name:
        lib.nameValuePair "${name}.${domain}" {
          service = "https://127.0.0.1:443";
          originRequest = {
            originServerName = originHost name;
            noTLSVerify = true;
          };
        };
    in
    {
      options.settings.containers.ingress = {
        tunnelId = lib.mkOption {
          type = lib.types.str;
          description = "Cloudflare tunnel ID for the public app routes.";
        };

        publicApps = lib.mkOption {
          type = lib.types.listOf (lib.types.strMatching "[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?");
          default = [ ];
          description = "Hostname labels to publish through Cloudflare. Each label must have a matching LAN Nginx virtual host.";
        };
      };

      config = {
        assertions = map (name: {
          assertion = builtins.hasAttr (originHost name) config.services.nginx.virtualHosts;
          message = "settings.containers.ingress.publicApps entry '${name}' requires Nginx virtual host '${originHost name}'.";
        }) publicApps;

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
