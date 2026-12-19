{ config, inputs, ... }:
let
  inherit (config.flake.modules) homeManager nixos;
in
{
  flake.nixosConfigurations.server = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [
      nixos.server
      inputs.home-manager.nixosModules.home-manager
    ];
  };

  flake.modules.nixos.server =
    { config, ... }:
    {
      imports = with nixos; [
        common
        home-manager
        server-features
      ];

      home-manager.users.${config.settings.user.username} = {
        imports = [ homeManager.terminal ];
        home.stateVersion = "26.05";
      };

      settings.user = {
        username = "lassance";
        email = "john.lassance@gmail.com";
      };

      networking.hostName = "server";
      system.stateVersion = "26.05";
    };
}
