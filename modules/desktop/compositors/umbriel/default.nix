{ config, ... }:
let
  # inherit (config.flake.modules.nixos) noctalia;
  inherit (config.flake.modules.nixos) ulws;
in
{
  flake.modules.nixos.umbriel =
    { inputs, pkgs, ... }:
    {
      imports = [
        ulws
        ./_umbriel-monitors.nix
      ];

      programs.umbriel = {
        enable = true;
        package = inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.default;
        portalPackage =
          inputs.umbriel.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-umbriel;
      };

      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };

      hj.xdg.config.files = {
        "umbriel/appearance.toml".source = ./appearance.toml;
        "umbriel/autostart.toml".source = ./autostart.toml;
        "umbriel/binds.toml".source = ./binds_ulws.toml;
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
