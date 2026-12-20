{
  flake.modules.nixos.fastfetch = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.fastfetch ];

    hj.xdg.config.files."fastfetch/config.jsonc".source = ./fastfetch.jsonc;
  };
}
