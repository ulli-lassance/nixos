{ config, ... }:
{
  flake.modules.nixos.base = {
    imports = with config.flake.modules.nixos; [
      base-settings
      base-core
      base-boot
      base-locale
      base-zram
      base-network
      base-nix
      base-packages
      base-shell
      base-sops
      base-users
      base-journald
      base-hjem
      base-security
      git
      micro
      fastfetch
    ];
  };
}
