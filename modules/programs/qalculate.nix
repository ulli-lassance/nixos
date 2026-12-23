{
  flake.modules.nixos.qalculate = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.qalculate-gtk ];
  };
}
