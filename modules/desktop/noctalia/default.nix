{
  flake.modules.nixos.noctalia =
    { config, pkgs, ... }:
    let
      avatar = builtins.path {
        path = ../assets/.remilia.jpg;
        name = "noctalia-avatar.jpg";
      };
      defaultWallpaper = ../assets/wallpapers/moon.jpg;
    in
    {
      programs.noctalia = {
        enable = true;
        systemd.enable = true;
      };

      hj.xdg.config.files."noctalia/config.toml".source =
        (pkgs.formats.toml { }).generate "noctalia.toml"
          {
            audio.enable_sounds = false;

            bar.Default = {
              background_opacity = 1;
              capsule_radius = 0;
              center = [ "workspaces" ];
              end = [
                "tray"
                "network"
                "notifications"
              ];
              layer = "auto";
              margin_edge = 0;
              margin_ends = 0;
              padding = 8;
              radius = 0;
              scale = 1.15;
              shadow = false;
              start = [
                "clock"
                "media"
                "volume"
                "input_volume"
              ];
              thickness = 30;
              widget_spacing = 15;
            };

            widget = {
              clock = {
                format = "{:%I:%M %p, %B %d}";
                tooltip_format = "%d/%m/%Y";
              };
              media.max_length = 450;
              workspaces = {
                scale = 1.1;
                show_labels = false;
              };
            };

            calendar.enabled = true;
            location.address = "Rio de Janeiro";
            lockscreen.transition = [ ];

            notification = {
              background_opacity = 1;
              border_width = 2.5;
              layer = "auto";
              offset_x = 0;
            };

            osd = {
              background_opacity = 1;
              border_width = 2.5;
            };

            plugins.enabled = [ ];

            shell = {
              avatar_path = "${avatar}";
              circular_avatar = false;
              corner_radius_scale = 0.0;
              font_family = "Noto Sans";
              launch_apps_as_systemd_services = config.programs.noctalia.systemd.enable;
              polkit_agent = true;
              settings_show_advanced = false;
              show_close_buttons = false;
              launcher = {
                categories = false;
                layout = "simple";
              };
              mpris.blacklist = [
                "Brave"
                "Librewolf"
                "Firefox"
              ];
              panel.border_width = 5.0;
              screenshot.directory = "${config.settings.user.home}/Pictures/Screenshots";
            };

            theme = {
              mode = "dark";
              source = "wallpaper";
              wallpaper_scheme = "soft";
              templates = {
                builtin_ids = [
                  "alacritty"
                  # "gtk3"
                  # "gtk4"
                  # "qt"
                  "luciole"
                  "mango"
                ];
                community_ids = [ "papirus-icons" ];
              };
            };

            wallpaper = {
              directory = "${config.settings.user.home}/Pictures/Wallpapers";
              transition = [ "zoom" ];
              transition_duration = 700;
              default.path = "${defaultWallpaper}";
            };
          };
    };
}
