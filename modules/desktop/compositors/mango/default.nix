{
  flake.modules.nixos.mango =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.mango.enable = true;

      systemd.packages = [ config.programs.mango.package ];

      environment.systemPackages = with pkgs; [
        vscodium
      ];

      hj.xdg.config.files = {
        "mango/animations.conf".source = ./animations.conf;
        "mango/appearance.conf".source = ./appearance.conf;
        "mango/autostart.conf".source = ./autostart.conf;
        "mango/binds.conf".source = ./binds.conf;
        "mango/colors.conf".source = ./colors.conf;
        "mango/config.conf".source = ./config.conf;
        "mango/env.conf".source = ./env.conf;
        "mango/input.conf".source = ./input.conf;
        "mango/rules.conf".source = ./rules.conf;
      };

      xdg.portal = {
        xdgOpenUsePortal = true;
        wlr = {
          enable = true;
          settings.screencast = {
            output_name = "DP-1";
            chooser_type = "none";
          };
        };

        config.mango = {
          "org.freedesktop.impl.portal.FileChooser" = [
            "luciole"
            "gtk"
          ];
          "org.freedesktop.impl.portal.Secret" = lib.mkForce "oo7-portal";
          "org.freedesktop.impl.portal.Inhibit" = lib.mkForce "gtk";
          "org.freedesktop.impl.portal.Screenshot" = "wlr";
          "org.freedesktop.impl.portal.ScreenCast" = "wlr";
        };
      };
    };
}
