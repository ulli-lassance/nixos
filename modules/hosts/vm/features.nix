{ config, ... }:
{
  flake.modules.nixos.vm-features = {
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

      # steam
      # mangohud
      # heroic
      # discord
      # localsend
      luciole
      gpu-screen-recorder
      papers
      # sonora
      mpv
      swayimg

      keyring
      ssh
      # virt-manager
      # bluetooth
      tuned
      pipewire
      resolved
    ];
  };
}
