{
  flake.modules.nixos.heroic =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      proton = config.settings.proton;
      # Heroic passes the discovery directory as PROTONPATH. Give UMU the
      # actual store path before it checks toolmanifest.vdf.
      umu = pkgs.writeShellScriptBin "umu-run" ''
        case "''${PROTONPATH-}" in
          ${lib.concatStringsSep "\n" (
            lib.mapAttrsToList (name: tool: ''
              ${lib.escapeShellArg "/usr/share/steam/compatibilitytools.d/${name}"})
                export PROTONPATH=${tool.steamcompattool}
                ;;
            '') proton.tools
          )}
        esac
        exec ${lib.getExe pkgs.umu-launcher-unwrapped} "$@"
      '';
    in
    {
      imports = [
        ./_mangohud.nix
        ./_proton.nix
      ];

      environment.systemPackages = [
        (pkgs.heroic.override {
          extraPkgs = _: [
            proton.mountPoint
            config.settings.mangohud.package
            umu
          ];
          extraBwrapArgs = [ proton.bwrapArg ];
        })
      ];
    };
}
