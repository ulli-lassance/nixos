{
  perSystem =
    { pkgs, ... }:
    {
      packages.nxdg = pkgs.callPackage ./_package.nix { };
    };

  flake.modules.nixos.nxdg =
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

      config = {
        programs.nxdg.xdgDirectory = lib.mkDefault ".local/var/nxdg";

        environment.systemPackages = [
          (pkgs.callPackage ./_package.nix {
            inherit (config.programs.nxdg) xdgDirectory defaultMode;
          })
        ];
      };
    };
}
