{
  flake.modules.nixos.latex =
    { pkgs, ... }:
    let
      texlive = pkgs.texliveSmall.withPackages (
        ps: with ps; [
          collection-binextra
          collection-fontsrecommended
          collection-langportuguese
          collection-latex
          collection-latexextra
          collection-latexrecommended
          collection-mathscience
          collection-pictures
          collection-plaingeneric
          collection-pstricks
          ec
          cm-super
        ]
      );
    in
    {
      environment.systemPackages = [
        texlive
        pkgs.biber
      ];
    };
}
