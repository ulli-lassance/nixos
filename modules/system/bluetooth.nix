{
  flake.modules.nixos.bluetooth =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      config = {
        hardware.bluetooth = {
          enable = true;
          powerOnBoot = true;
          settings = {
            General = {
              Experimental = true;
              FastConnectable = true;
            };
            Policy = {
              AutoEnable = true;
            };
          };
        };
      }
      // lib.optionalAttrs (options ? preservation) {
        preservation.preserveAt."/persistant".directories =
          lib.mkIf (config.preservation.enable && config.hardware.bluetooth.enable)
            [
              {
                directory = "/var/lib/bluetooth";
                mode = "0700";
              }
            ];
      };
    };
}
