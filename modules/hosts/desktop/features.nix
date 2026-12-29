{ config, ... }:
{
  flake.modules.nixos.desktop-features = {
    imports = with config.flake.modules.nixos; [
      greetd
      fonts
      theme
      xdg

      # desktop
      umbriel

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
      resolved
      # virt-manager
      # bluetooth
      pipewire
      microphone-filter
      avahi
      desktop-vpn
    ];

    # Use server's technitium dns.
    networking.nameservers = [ "192.168.15.3" ];
  };
}
