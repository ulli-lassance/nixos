{
  flake.modules.nixos.umbriel = { pkgs, ... }: {
    imports = [ ./_monitors.nix ];

    programs.umbriel.enable = true;

    hj.xdg.config.files = {
      "umbriel/appearance.toml".source = ./appearance.toml;
      "umbriel/autostart.toml".source = ./autostart.toml;
      "umbriel/binds.toml".source = ./binds.toml;
      "umbriel/colors.toml".source = ./colors.toml;
      "umbriel/config.toml".source = ./config.toml;
      "umbriel/env.toml".source = ./env.toml;
      "umbriel/input.toml".source = ./input.toml;
      "umbriel/layout.toml".source = ./layout.toml;
      "umbriel/rules.toml".source = ./rules.toml;
    };

    xdg.portal = {
      xdgOpenUsePortal = true;
      config.umbriel = {
        default = [
          "umbriel"
          "gtk"
        ];
        "org.freedesktop.impl.portal.FileChooser" = [
          "luciole"
          "gtk"
        ];
        "org.freedesktop.impl.portal.Secret" = "oo7-portal";
        "org.freedesktop.impl.portal.Inhibit" = "gtk";
      };
    };
  };
}
