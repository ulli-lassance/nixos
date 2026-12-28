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
      avahi
      desktop-vpn
    ];

    # networking.nameservers = [ "192.168.15.3" ];
    # services.resolved.settings.Resolve.DNSOverTLS = "no";

    networking.nameservers = [ "192.168.15.3#technitium.lan.lassance.net.br" ];
    services.resolved.settings.Resolve.DNSOverTLS = "opportunistic";
  };
}
