{ inputs, ... }:
{
  flake.modules.nixos.base-hjem = { config, lib, ... }: {
    imports = [
      inputs.hjem.nixosModules.default
      (lib.mkAliasOptionModule [ "hj" ] [ "hjem" "users" config.settings.user.username ])
    ];

    hjem.clobberByDefault = lib.mkDefault true;
    hj.enable = true;
  };
}
