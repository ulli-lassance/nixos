{
  flake.modules.nixos.pinta = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.pinta ];
  };
}
