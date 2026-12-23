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
      qalculate
      # qbittorrent
      # inkscape
      pinta
      # libreoffice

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
      lix
      desktop-vpn
    ];
  };
}
