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
      sops-host-credentials
      server-features
      ./_hardware.nix
    ];

    settings.user.username = "lassance";

    networking.hostName = "server";
    system.stateVersion = "26.05";
  };
}
