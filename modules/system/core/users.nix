{
  flake.modules.nixos.system-users =
    { config, secretFiles, ... }:
    {
      sops.secrets = {
        "user_password" = {
          sopsFile = secretFiles.core;
          neededForUsers = true;
        };
        "root_password" = {
          sopsFile = secretFiles.core;
          neededForUsers = true;
        };
      };

      users = {
        users."${config.settings.user.username}" = {
          isNormalUser = true;
          uid = 1000;
          createHome = true;
          home = "${config.settings.user.home}";
          extraGroups = [
            "networkmanager"
            "wheel"
          ];
          hashedPasswordFile = config.sops.secrets."user_password".path;
        };

        users.root = {
          hashedPasswordFile = config.sops.secrets."root_password".path;
        };
      };

      security = {
        sudo.execWheelOnly = true;
      };

      users.mutableUsers = false;
    };
}
