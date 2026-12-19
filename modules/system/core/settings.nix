{
  flake.modules.nixos.system-settings =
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
        name = mkOption {
          type = types.str;
          default = config.settings.user.username;
          description = "Name used for Git commits.";
        };
        email = mkOption {
          type = types.str;
          description = "Email used for Git commits and ACME.";
        };
      };
    };
}
