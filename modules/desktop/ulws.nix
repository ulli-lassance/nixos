{ config, ... }:
let
  inherit (config.flake.modules.nixos) assets;
in
{
  flake.modules.nixos.ulws =
    {
      config,
      lib,
      pkgs,
      inputs,
      ...
    }:
    {
      key = "desktop/ulws";

      imports = [
        assets
        inputs.ulws.nixosModules.default
      ];

      programs.ulws = {
        enable = true;
        package = inputs.ulws.packages.${pkgs.stdenv.hostPlatform.system}.default;
        systemd.enable = true;
      };

      systemd.user = lib.mkIf config.programs.ulws.systemd.enable {
        services.ulws.restartTriggers = [
          config.hj.xdg.config.files."ulws/config.toml".source
        ];
      };

      hj.xdg.config.files."ulws/config.toml".source = (pkgs.formats.toml { }).generate "ulws.toml" {
        wallpaper = "${config.settings.assets.wallpaper}";
        screenshot_directory = "${config.settings.user.home}/Pictures/Screenshots";

        polkit = true;
        clipboard = true;

        appearance = {
          font_family = "JetBrainsMono Nerd Font Propo";
          font_size = 16;
          border_width = 3;
        };
      };
    };
}
