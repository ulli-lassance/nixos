{
  flake.modules.nixos.base-security = {
    security = {
      polkit = {
        enable = true;

        extraConfig = ''
          polkit.addRule(function(action, subject) {
            if (
              action.id == "org.freedesktop.login1.reboot" ||
              action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
              action.id == "org.freedesktop.login1.power-off" ||
              action.id == "org.freedesktop.login1.power-off-multiple-sessions" ||
              action.id == "org.freedesktop.login1.suspend" ||
              action.id == "org.freedesktop.login1.suspend-multiple-sessions"
            ) {
              if (subject.isInGroup("wheel")) {
                return polkit.Result.YES;
              }
            }
          });
        '';
      };

      sudo.enable = false;

      run0 = {
        enable = true;
        sudo-shim.enable = true;
        persistentAuth.enable = true;
      };
    };
  };
}
