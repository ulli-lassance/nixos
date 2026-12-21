{
  flake.modules.nixos.greetd =
    {
      lib,
      pkgs,
      config,
      options,
      ...
    }:
    {
      config = {
        services.greetd = {
          enable = true;
          useTextGreeter = true;
          settings = {
            default_session = {
              user = "greeter";
              command = lib.concatStringsSep " " [
                "${pkgs.tuigreet}/bin/tuigreet"
                "--time"
                "--time-format '%H:%M'"
                "--sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions"
                "--asterisks"
                "--remember"
                "--remember-user-session"
              ];
            };
          };
        };
      }
      // lib.optionalAttrs (options ? preservation) {
        # tuigreet --remember and --remember-user-session store their selections here.
        preservation.preserveAt."/persistant".directories =
          lib.mkIf (config.preservation.enable && config.services.greetd.enable)
            [
              {
                directory = "/var/cache/tuigreet";
                user = "greeter";
                group = "greeter";
              }
            ];
      };
    };
}
