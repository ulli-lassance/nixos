{
  flake.modules.nixos.vscodium =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dataDir = ".local/share/VSCodium";
      sharedDataDir = "${dataDir}/shared-data";

      # Use the same checkout as nh, including this host's package and option definitions.
      flake = "(builtins.getFlake ${builtins.toJSON config.settings.user.flakePath})";
      host = "${flake}.nixosConfigurations.${builtins.toJSON config.networking.hostName}";
      settings = {
        "editor.fontFamily" = "JetBrainsMono Nerd Font Mono";
        "editor.fontSize" = 16.0;
        "editor.unicodeHighlight.allowedCharacters".u001b = true;
        "editor.wordWrap" = "on";
        "git.autofetch" = true;
        "git.openRepositoryInParentFolders" = "always";
        "git.suggestSmartCommit" = false;
        "security.workspace.trust.enabled" = false;
        "telemetry.editStats.enabled" = false;
        "telemetry.feedback.enabled" = false;
        "window.newWindowProfile" = "Default";
        "window.zoomLevel" = 0.6;
        "workbench.startupEditor" = "none";
        "nix.enableLanguageServer" = true;
        "nix.hiddenLanguageServerErrors" = [ "textDocument/definition" ];
        "nix.serverPath" = "nixd";
        "nix.serverSettings".nixd = {
          formatting.command = [ "nixfmt" ];
          nixpkgs.expr = "${host}.pkgs";
          options.nixos.expr = "${host}.options";
        };
        "update.showReleaseNotes" = false;
        "diffEditor.ignoreTrimWhitespace" = false;
        "window.titleBarStyle" = "native";
      };
    in
    {
      programs.vscode = {
        enable = true;
        package = pkgs.vscodium.overrideAttrs (old: {
          postPatch = old.postPatch + ''
            product=resources/app/product.json
            jq --arg dataDir '${dataDir}' --arg sharedDataDir '${sharedDataDir}' \
              '.dataFolderName = $dataDir | .sharedDataFolderName = $sharedDataDir' \
              "$product" > "$product.tmp"
            mv "$product.tmp" "$product"
          '';

          # The native CLI does not read product.json when picking its data directory.
          postFixup = old.postFixup + ''
            wrapProgram "$out/lib/vscode/bin/codium-tunnel" \
              --run 'export VSCODE_CLI_DATA_DIR="''${VSCODE_CLI_DATA_DIR:-$HOME/${dataDir}/cli}"'
          '';
        });
        extensions = with pkgs.vscode-extensions; [
          jnoortheen.nix-ide
          james-yu.latex-workshop
          tamasfe.even-better-toml
        ];
      };

      environment.systemPackages = with pkgs; [
        nixd
        nixfmt
      ];

      # VSCodium creates argv.json before it creates any missing parent directories.
      systemd.user.tmpfiles.users.${config.settings.user.username}.rules = [
        "d %h/${dataDir} - - - -"
      ];

      hj.xdg.config.files."VSCodium/User/settings.json" = {
        source = (pkgs.formats.json { }).generate "vscodium-settings.json" settings;
        clobber = true;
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
