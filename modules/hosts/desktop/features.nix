{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      fonts
      theme
      xdg
      mango
      noctalia
      brave
      alacritty
      vscodium
      desktop-hardware
      graphics-amd
      steam
      mangohud
      heroic
      discord
      localsend
      luciole
      gpu-screen-recorder
      papers
      sonora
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
