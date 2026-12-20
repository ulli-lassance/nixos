{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.server = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.server ];
  };

  flake.modules.nixos.server = {
    imports = with nixos; [
      base
      server-features
    ];

    settings.user = {
      username = "lassance";
      email = "john.lassance@gmail.com";
    };

    networking.hostName = "server";
    system.stateVersion = "26.05";
  };
}
