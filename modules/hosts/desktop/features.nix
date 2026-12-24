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
      nxdg
      discord
      localsend
      luciole
      qalculate
      # qbittorrent
      # libreoffice

      # gaming
      steam
      heroic

      # media programs
      ffmpeg
      gpu-screen-recorder
      papers
      sonora
      mpv
      swayimg
      # inkscape
      pinta

      # services
      podman
      keyring
      ssh
      # virt-manager
      # bluetooth
      pipewire
      microphone-filter
      resolved
      lix
      desktop-vpn
    ];
  };
}
