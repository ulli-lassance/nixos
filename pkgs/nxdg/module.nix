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
      description = "Persistent application home and XDG root. Relative paths are resolved against the invoking user's home directory.";
    };

    defaultMode = lib.mkOption {
      type = lib.types.enum [
        "persistent"
        "ephemeral"
      ];
      default = "persistent";
      description = "Whether wrapped commands share a persistent home or each get a fresh one.";
    };
  };

  config.environment.systemPackages = [
    (pkgs.callPackage ./default.nix {
      inherit (config.programs.nxdg) xdgDirectory defaultMode;
    })
  ];
}
