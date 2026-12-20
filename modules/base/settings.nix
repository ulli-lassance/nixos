{
  flake.modules.nixos.base-settings =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
    in
    {
      options.settings.user = {
        username = mkOption { type = types.str; };
        home = mkOption {
          type = types.str;
          default = "/home/${config.settings.user.username}";
          description = "Home directory of the primary user.";
        };
        gitName = mkOption {
          type = types.str;
          default = "ulli-lassance";
          description = "Name used for Git commits.";
        };
        gitEmail = mkOption {
          type = types.str;
          default = "237070938+ulli-lassance@users.noreply.github.com";
          description = "Email used for Git commits.";
        };
        flakePath = mkOption {
          type = types.str;
          default = "${config.settings.user.home}/nixos";
          description = "Default flake directory.";
        };
      };
    };
}
