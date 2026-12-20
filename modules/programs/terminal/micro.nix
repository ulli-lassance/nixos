{
  flake.modules.nixos.micro = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.micro ];

    hj.xdg.config.files."micro/settings.json".text = ''
      {
        "colorscheme": "simple",
        "clipboard": "terminal"
      }
    '';
  };
}
