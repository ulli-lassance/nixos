{
  flake.modules.nixos.tuned =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      config = {
        services.tuned = {
          enable = true;
          ppdSupport = true;
        };
      }
      // lib.optionalAttrs (options ? preservation) {
        preservation.preserveAt."/persistant" =
          lib.mkIf (config.preservation.enable && config.services.tuned.enable)
            {
              directories = [ "/var/lib/tuned" ];
              files = [
                "/etc/tuned/active_profile"
                "/etc/tuned/profile_mode"
              ];
            };
      };
    };
}
