{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      fonts
      theme
      xdg
      mango
      umbriel
      noctalia
      brave
      alacritty
      vscodium
      steam
      heroic
      discord
      localsend
      luciole
      gpu-screen-recorder
      papers
      sonora
      mpv
      swayimg

      podman
      keyring
      ssh
      # virt-manager
      # bluetooth
      tuned
      pipewire
      microphone
      resolved
      desktop-vpn
    ];
  };
}
