{
  flake.modules.nixos.lix =
    { pkgs, ... }:
    {
      nixpkgs.overlays = [
        (final: _prev: {
          nix = final.lix;
        })
      ];

      nix.package = pkgs.lix;
    };
}
