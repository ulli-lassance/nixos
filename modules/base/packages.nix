{ config, ... }:
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        git
        micro
        fastfetch
      ];

      environment.systemPackages = with pkgs; [
        tree
        fd
        ripgrep
        bat
        fzf
        jq
        btop
        nvtop
        eza
      ];
    };
}
