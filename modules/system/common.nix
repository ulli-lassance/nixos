{ config, ... }:
{
  flake.modules.nixos.common = {
    imports = with config.flake.modules.nixos; [
      system-settings
      system-boot
      system-locale
      system-zram
      system-network
      system-nix
      system-packages
      system-shell
      system-sops
      system-users
      system-journald
    ];
  };
}
