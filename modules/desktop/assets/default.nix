{
  flake.modules.nixos.assets =
    { lib, ... }:
    {
      options.settings.assets = {
        wallpaper = lib.mkOption {
          type = lib.types.path;
          default = ./wallpaper.jpg;
          description = "Desktop wallpaper.";
        };

        avatar = lib.mkOption {
          type = lib.types.path;
          default = ./avatar.jpg;
          description = "User avatar.";
        };
      };
    };
}
