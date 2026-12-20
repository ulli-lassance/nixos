{
  flake.modules.nixos.alacritty = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.alacritty ];

    hj.xdg.config.files = {
      "alacritty/alacritty.toml".source = ./alacritty.toml;
      "alacritty/themes/default.toml".source = ./themes/default.toml;
    };
  };
}
