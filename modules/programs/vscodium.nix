{
  flake.modules.nixos.vscodium =
    { lib, pkgs, ... }:
    {
      programs.vscode = {
        enable = true;
        package = pkgs.vscodium.overrideAttrs (old: {
          # Both fields are home-relative, including the location of argv.json.
          postPatch = old.postPatch + ''
            product=resources/app/product.json
            jq '.dataFolderName = ".local/share/VSCodium" |
                .sharedDataFolderName = ".local/share/VSCodium/shared-data"' \
              "$product" > "$product.tmp"
            mv "$product.tmp" "$product"
          '';
        });
        extensions = with pkgs.vscode-extensions; [
          jnoortheen.nix-ide
          james-yu.latex-workshop
          tamasfe.even-better-toml
        ];
      };

      environment.systemPackages = with pkgs; [
        nil
        nixfmt
      ];

      hj.xdg.config.files."VSCodium/User/settings.json" = {
        source = ./vscodium-settings.json;
        type = "copy";
        permissions = "0600";
        clobber = false;
      };

      hj.xdg.mime-apps.default-applications = lib.genAttrs [
        "text/plain"
        "text/markdown"
        "text/x-script.python"
        "text/x-python"
        "application/json"
        "application/x-shellscript"
      ] (_: "codium.desktop");
    };
}
