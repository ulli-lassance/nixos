{ config, inputs, ... }:
let
  inherit (config.flake.modules) homeManager nixos;
in
{
  flake.nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [
      nixos.desktop
      inputs.home-manager.nixosModules.home-manager
    ];
  };

  flake.modules.nixos.desktop =
    { config, ... }:
    {
      imports = with nixos; [
        common
        home-manager
        desktop-features
      ];

      home-manager.users.${config.settings.user.username} = {
        imports = [
          homeManager.terminal
          homeManager.graphical
        ];
        home.stateVersion = "26.05";
      };

      settings.user = {
        username = "lassance";
        email = "john.lassance@gmail.com";
      };

      networking.hostName = "desktop";
      system.stateVersion = "26.05";
    };
}
