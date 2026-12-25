{
  flake.modules.nixos.proton =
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
      toolLinks = pkgs.linkFarm "proton-tools" (
        lib.mapAttrs (_: package: package.steamcompattool) proton.tools
      );
    in
    {
      # Deduplicate the module when Steam and Heroic both import it.
      key = "gaming/proton";

      options.settings.proton = {
        tools = lib.mkOption {
          type = lib.types.attrsOf lib.types.package;
          description = "Shared Proton packages with a steamcompattool output, keyed by launcher display name.";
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
    };
}
