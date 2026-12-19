{
  flake.modules.nixos.mango = { pkgs, ... }: {
    programs.mango = {
      enable = true;
      package = pkgs.mango;
    };

    xdg.portal = {
      enable = true;
      xdgOpenUsePortal = true;
      wlr = {
        enable = true;
        settings = { };
      };

      extraPortals = with pkgs; [
        xdg-desktop-portal-gtk
      ];

      config = {
        mango = {
          default = [
            "gtk"
          ];
          "org.freedesktop.impl.portal.FileChooser" = "gtk";
          "org.freedesktop.impl.portal.Secret" = "oo7-portal";
          "org.freedesktop.impl.portal.Inhibit" = "none";
          "org.freedesktop.impl.portal.ScreenCast" = "wlr";
          "org.freedesktop.impl.portal.Screenshot" = "wlr";
        };
      };
    };
  };
}
