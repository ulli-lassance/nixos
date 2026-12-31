{ config, ... }:
{
  flake.modules.nixos.base = {
    imports = with config.flake.modules.nixos; [
      bash
      fish

      fzf
      zoxide

      bat
      eza
      fastfetch
      git
      micro
      terminal-packages
    ];

    environment.localBinInPath = true;
    environment.variables.EDITOR = "micro";
  };
}
