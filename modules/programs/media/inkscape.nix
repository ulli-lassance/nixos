{
  flake.modules.nixos.inkscape = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.inkscape
      # used for latex formulas
      (pkgs.texliveSmall.withPackages (tex: [
        tex.standalone
        tex.preview
      ]))
    ];
  };
}
