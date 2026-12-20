{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      fonts
      theme
      mango
      noctalia
      brave
      alacritty
      desktop-hardware
      graphics-amd
      steam
      localsend
      seahorse
      thunar
      mpv
      swayimg

      keyring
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
