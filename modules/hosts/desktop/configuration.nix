{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.desktop = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.desktop ];
  };

  flake.modules.nixos.desktop = {
    imports = with nixos; [
      base
      desktop-features
      desktop-hardware
    ];

    settings.user.username = "ulli";

    networking.hostName = "nixos-btw";
    system.stateVersion = "26.11";
  };
}
