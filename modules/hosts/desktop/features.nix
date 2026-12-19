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
      # {
      #   imports = [ waydroid ];
      #   settings.waydroid.renderNode = "/dev/dri/by-path/pci-0000:03:00.0-render";
      # }
      desktop-keyring
      polkit
      tuned

      ssh
      virt-manager
      bluetooth
      audio
    ];
  };
}
