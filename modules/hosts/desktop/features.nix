{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      desktop-fonts
      mango
      desktop-hardware
      graphics-amd
      steam
      localsend
      seahorse
      thunar

      desktop-keyring
      polkit

      ssh
      # virt-manager
      # bluetooth
      tuned
      pipewire
      resolved
    ];
  };
}
