{ config, ... }:
let
  inherit (config.flake.modules.nixos) noctalia;
in
{
  flake.modules.nixos.mango =
    {
      inputs,
      config,
      lib,
      pkgs,
      ...
    }:
    {
      imports = [
        noctalia
        ./_mango-monitors.nix
      ];

      programs.mango = {
        enable = true;
        package = inputs.mango.packages.${pkgs.stdenv.hostPlatform.system}.default;
      };

      systemd.packages = [ config.programs.mango.package ];

      systemd.user.targets.mango-session = {
        overrideStrategy = "asDropin";
        wants = [ "xdg-desktop-autostart.target" ];
        before = [ "xdg-desktop-autostart.target" ];
      };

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
          settings.screencast.chooser_type = "none";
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
