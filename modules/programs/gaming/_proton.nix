{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  proton = config.settings.proton;
  toolsDir = "share/steam/compatibilitytools.d";
  toolLinks = pkgs.runCommand "nyx-proton-tools" { } ''
    mkdir -p "$out"
    ${lib.concatStringsSep "\n" (
      lib.mapAttrsToList (
        name: package: ''ln -s ${package.steamcompattool} "$out"/${lib.escapeShellArg name}''
      ) proton.tools
    )}
  '';
in
{
  options.settings.proton = {
    tools = lib.mkOption {
      type = lib.types.attrsOf lib.types.package;
      readOnly = true;
      description = "The shared Proton packages, keyed by their launcher display names.";
    };

    mountPoint = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = "Package creating the Proton tools mount point inside a launcher's FHS environment.";
    };

    bwrapArg = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      description = "Read-only bubblewrap mount exposing the shared Proton tools.";
    };
  };

  config.settings.proton = {
    tools = {
      GE-Proton-Nyx = inputs.chaotic.packages.${pkgs.stdenv.hostPlatform.system}.proton-ge-bin_edge;
      Proton-CachyOS-Nyx =
        inputs.chaotic.packages.${pkgs.stdenv.hostPlatform.system}.proton-cachyos-bin_edge;
    };

    mountPoint = pkgs.writeTextDir "${toolsDir}/.keep" "";
    # Bind after assembly so the FHS builder doesn't flatten the directory links.
    # UMU resolves those links back to the store before starting its own runtime.
    bwrapArg = "--ro-bind ${toolLinks} /usr/${toolsDir}";
  };
}
