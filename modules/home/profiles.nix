{ config, ... }:
{
  flake.modules.homeManager = {
    terminal = {
      imports = with config.flake.modules.homeManager; [
        micro
        git
        fastfetch
      ];
    };

    graphical = { };
  };

  flake.modules.nixos.home-manager.home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
  };
}
