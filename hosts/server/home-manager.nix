{ config, ... }:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";

    users.${config.settings.user.username} =
      { osConfig, ... }:
      {
        imports = [ ../../home/terminal ];
        home.stateVersion = osConfig.settings.stateVersion;
      };
  };
}
