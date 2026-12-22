{ inputs, ... }:
{
  flake.modules.nixos.base =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      imports = [
        inputs.hjem.nixosModules.default
        (lib.mkAliasOptionModule [ "hj" ] [ "hjem" "users" config.settings.user.username ])
      ];

      config =
        {
          hjem.clobberByDefault = lib.mkDefault true;
          hj.enable = true;
        }
        // lib.optionalAttrs (options ? preservation) {
          preservation.preserveAt."/persistant".directories =
            lib.mkIf (config.preservation.enable && config.hj.enable)
              [ "/var/lib/hjem" ];
        };
    };
}
