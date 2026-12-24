{ inputs, ... }:
let
  package = inputs.self.outPath + "/pkgs/nxdg";
in
{
  perSystem =
    { pkgs, ... }:
    {
      packages.nxdg = pkgs.callPackage package { };
    };

  flake.modules.nixos.nxdg =
    { lib, ... }:
    {
      imports = [ (package + "/module.nix") ];
      programs.nxdg = {
        xdgDirectory = lib.mkDefault ".local/var/nxdg";
        defaultMode = "persistent";
      };
    };
}
