{
  perSystem =
    { pkgs, ... }:
    {
      packages.mangohud-configured = pkgs.callPackage ./_package.nix { };
    };
}
