{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.vm ];
  };

  flake.modules.nixos.vm = {
    imports = with nixos; [
      base
      vm-features
      vm-hardware
    ];

    settings.user.username = "ulli";

    networking.hostName = "vm-nixos";

    system.stateVersion = "26.11";
  };
}
