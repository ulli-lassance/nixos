{
  flake.modules.nixos.base-network =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      config = {
        networking = {
          networkmanager.enable = true;

          nftables.enable = true;

          firewall = {
            enable = true;
            allowPing = true;
            allowedTCPPorts = [ ];
            allowedUDPPorts = [ ];
            checkReversePath = "loose";
          };

          nameservers = [
            "1.1.1.1"
            "1.0.0.1"
          ];
        };
      }
      // lib.optionalAttrs (options ? preservation) {
        preservation.preserveAt."/persistant".directories =
          lib.mkIf (config.preservation.enable && config.networking.networkmanager.enable)
            [
              "/var/lib/NetworkManager"
              {
                directory =
                  config.networking.networkmanager.settings.keyfile.path or "/etc/NetworkManager/system-connections";
                mode = "0700";
              }
            ];
      };
    };
}
