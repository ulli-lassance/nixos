{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.vm-features = {
    imports = with nixos; [
      fonts
      xdg
      plasma
      # brave
      # vscodium

      # steam
      # heroic
      # discord
      # localsend
      # gpu-screen-recorder
      # papers
      # sonora
      # mpv
      # swayimg

      ssh
      pipewire
      resolved
    ];
  };
}
