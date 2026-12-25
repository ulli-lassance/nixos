{
  perSystem =
    { pkgs, ... }:
    {
      packages.xlm-rb = pkgs.callPackage ./_package.nix { };
    };
}
