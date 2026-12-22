{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      fonts
      theme
      xdg

      # desktop
      mango
      umbriel
      noctalia

      # programs
      brave
      alacritty
      vscodium
      steam
      heroic
      discord
      localsend
      luciole

      # media programs
      gpu-screen-recorder
      papers
      sonora
      mpv
      swayimg

    
      # services
      podman
      keyring
      ssh
      # virt-manager
      # bluetooth
      # tuned
      pipewire
      microphone
      resolved
      desktop-vpn
    ];
  };
}
