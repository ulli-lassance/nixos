{
  flake.modules.nixos.swayimg = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.swayimg ];

    hj.xdg.config.files."swayimg/init.lua".source = ./init.lua;
  };
}
