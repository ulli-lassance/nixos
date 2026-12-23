{
  flake.modules.nixos.base =
    { config, ... }:
    {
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
        };
        mutableUsers = false;
      };
    };
}
