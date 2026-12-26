{
  flake.modules.nixos.eza =
    { pkgs, ... }:
    let
      eza = pkgs.symlinkJoin {
        name = "eza-configured";
        paths = [ pkgs.eza ];
        nativeBuildInputs = [ pkgs.makeWrapper ];
        postBuild = ''
          wrapProgram "$out/bin/eza" \
            --add-flags "--icons --group-directories-first --header --octal-permissions --no-permissions --hyperlink --no-quotes"
        '';
      };

      tree = pkgs.writeShellApplication {
        name = "tree";
        runtimeInputs = [
          pkgs.eza
          pkgs.coreutils
        ];
        text = ''
          if (( $# == 0 )); then
            set -- .
          elif [[ -L ''${!#} ]]; then
            # Follow a symlink passed as the root without following nested links.
            root=$(readlink -f -- "''${!#}")
            set -- "''${@:1:$#-1}" "$root"
          fi

          exec eza -a --git-ignore --tree --hyperlink --no-quotes --level 5 "$@"
        '';
      };
    in
    {
      environment.systemPackages = [
        eza
        tree
      ];

      environment.shellAliases = {
        cls = "command ls";
        ls = "eza";
        ll = "eza -l";
        la = "eza -la";
        lt = "eza --tree";
      };
    };
}
