{
  flake.modules.nixos.sonora = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.sonora ];
  };
}
