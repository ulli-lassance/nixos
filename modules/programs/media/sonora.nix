{ inputs, ... }:
{
  flake.modules.nixos.sonora = {
    imports = [ inputs.sonora.nixosModules.default ];

    programs.sonora.enable = true;

    nix.settings = {
      extra-substituters = [ "https://sonora.cachix.org" ];
      extra-trusted-public-keys = [
        "sonora.cachix.org-1:qbPeDsvZPbwUWHpQS5Oe0bjz5oHAVscHem+MCzwrc9Q="
      ];
    };
  };
}
