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
      sops-host-credentials
      desktop-features
      ./_hardware.nix
      ./_desktop-monitors.nix
      ./_disko.nix
      ./_preservation.nix
    ];

    settings.user = {
      username = "ulli";
      flakePath = "/home/ulli/Projects/nixos";
    };

    networking.hostName = "desktop";
    system.stateVersion = "26.11";
  };
}
