{
  flake.modules.nixos.noctalia =
    {
      config,
      lib,
      pkgs,
      inputs,
      ...
    }:
    let
      avatar = builtins.path {
        path = ./avatar.jpg;
        name = "noctalia-avatar.jpg";
      };
      defaultWallpaper = ./wallpaper-default.jpg.jpg;
      hasPackage =
        name: lib.any (pkg: (pkg.pname or pkg.name or "") == name) config.environment.systemPackages;
      builtinTemplateIds =
        lib.optionals (hasPackage "alacritty") [ "alacritty" ]
        ++ lib.optionals (hasPackage "luciole") [ "luciole" ]
        ++ lib.optional config.programs.mango.enable "mango"
        ++ lib.optional config.programs.umbriel.enable "umbriel";
    in
    {
      key = "desktop/noctalia";

      programs.noctalia = {
        enable = true;
        package = inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default;
        systemd.enable = true;
      };

      # if using the flake package
      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };

      systemd.user = lib.mkIf config.programs.noctalia.systemd.enable {
        services.noctalia = {
          serviceConfig.Type = "notify";
          restartTriggers = [
            config.hj.xdg.config.files."noctalia/config.toml".source
          ];
        };

        targets.tray = {
          description = "System Tray";
          requires = [ "noctalia.service" ];
          after = [ "noctalia.service" ];
          wantedBy = [ "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          # Noctalia starts after the session target, so that target must not wait for the tray.
          unitConfig.DefaultDependencies = false;
        };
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
                enable_builtin_templates = true;
                builtin_ids = builtinTemplateIds;
                community_ids = [ ];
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
