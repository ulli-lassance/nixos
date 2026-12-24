{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.programs.nxdg = {
    xdgDirectory = lib.mkOption {
      type = lib.types.nonEmptyStr;
      default = ".local/share/nxdg";
      description = "Persistent root for redirected XDG directories. Relative paths are resolved against the invoking user's home directory.";
    };

    defaultMode = lib.mkOption {
      type = lib.types.enum [
        "persistent"
        "ephemeral"
      ];
      default = "persistent";
      description = "Whether nxdg uses persistent or fresh XDG directories for each wrapped command.";
    };
  };

  config.environment.systemPackages = [
    (pkgs.callPackage ./default.nix {
      inherit (config.programs.nxdg) xdgDirectory defaultMode;
      nix = config.nix.package;
    })
  ];
}
