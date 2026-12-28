{
  flake.modules.nixos.base =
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
          resolvconf.enable = false;

          nftables.enable = true;

          firewall = {
            enable = true;
            allowPing = true;
            checkReversePath = "loose";
          };
        };

        # Resolved provides its own stub symlink when enabled.
        environment.etc."resolv.conf".source = lib.mkIf (
          !config.services.resolved.enable
        ) "/run/NetworkManager/resolv.conf";
      }
      // lib.optionalAttrs (options ? preservation) {
        preservation.preserveAt."/persist".directories =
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
