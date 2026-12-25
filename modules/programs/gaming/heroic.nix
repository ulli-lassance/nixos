{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.heroic =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      packages = inputs.self.packages.${pkgs.stdenv.hostPlatform.system};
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
      imports = [ nixos.proton ];

      environment.systemPackages = [
        (pkgs.heroic.override {
          extraPkgs = _: [
            proton.mountPoint
            packages.mangohud-configured
            umu
          ];
          extraBwrapArgs = [ proton.bwrapArg ];
        })
      ];
    };
}
