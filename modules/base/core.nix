{ config, ... }:
{
  flake.modules.nixos.base = { lib, ... }: {
    imports = [
      config.flake.modules.nixos.base-sops
    ];

    documentation.nixos.enable = false;
    environment.defaultPackages = lib.mkForce [ ];
    programs.nano.enable = lib.mkForce false;
    programs.command-not-found.enable = false;
    system.tools.nixos-rebuild.enable = false;

    # cap journald logs
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
      };
    };
  };
}
