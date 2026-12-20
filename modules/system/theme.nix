{
  flake.modules.nixos.theme =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      gtkSettings = {
        "gtk-theme-name" = "adw-gtk3-dark";
        "gtk-icon-theme-name" = "Papirus-Dark";
        "gtk-font-name" = "Noto Sans 12";
        "gtk-cursor-theme-name" = "Bibata-Modern-Ice";
        "gtk-cursor-theme-size" = 24;
        "gtk-sound-theme-name" = "default";
        "gtk-error-bell" = 0;
        "gtk-application-prefer-dark-theme" = 1;
      };

      gtk3Settings = gtkSettings // {
        "gtk-toolbar-style" = "GTK_TOOLBAR_ICONS";
        "gtk-toolbar-icon-size" = "GTK_ICON_SIZE_LARGE_TOOLBAR";
        "gtk-button-images" = 0;
        "gtk-menu-images" = 0;
        "gtk-enable-event-sounds" = 0;
        "gtk-enable-input-feedback-sounds" = 0;
        "gtk-xft-antialias" = 1;
        "gtk-xft-hinting" = 1;
        "gtk-xft-hintstyle" = "hintfull";
        "gtk-xft-rgba" = "rgb";
      };

      qt6ctSettings = {
        Appearance = {
          color_scheme_path = "${config.hj.xdg.config.directory}/qt6ct/style-colors.conf";
          custom_palette = true;
          icon_theme = "Papirus-Dark";
          standard_dialogs = "xdgdesktopportal";
          style = "kvantum";
        };

        Fonts = {
          fixed = ''"JetBrainsMono Nerd Font,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0"'';
          general = ''"Noto Sans,12,-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0"'';
        };

        Interface = {
          activate_item_on_single_click = 1;
          buttonbox_layout = 0;
          cursor_flash_time = 1000;
          dialog_buttons_have_icons = 1;
          double_click_interval = 400;
          gui_effects = "@Invalid()";
          keyboard_scheme = 2;
          menus_have_icons = true;
          show_shortcuts_in_context_menus = true;
          stylesheets = "@Invalid()";
          toolbutton_style = 4;
          underline_shortcut = 1;
          wheel_scroll_lines = 3;
        };

        Troubleshooting = {
          force_raster_widgets = 1;
          ignored_applications = "@Invalid()";
        };
      };

      toINI = lib.generators.toINI { };
    in
    {
      environment.systemPackages = with pkgs; [
        adw-gtk3
        bibata-cursors
        papirus-icon-theme
        qt6Packages.qt6ct
        qt6Packages.qtstyleplugin-kvantum
      ];

      qt = {
        enable = true;
      };

      environment.sessionVariables = {
        QT_QPA_PLATFORMTHEME = "qt6ct";
        QT_STYLE_OVERRIDE = "kvantum";
        XCURSOR_THEME = "Bibata-Modern-Ice";
        XCURSOR_SIZE = "24";
      };

      xdg.icons.fallbackCursorThemes = [ "Bibata-Modern-Ice" ];

      programs.dconf = {
        enable = true;
        profiles.user.databases = [
          {
            settings."org/gnome/desktop/interface" = {
              color-scheme = "prefer-dark";
              cursor-size = lib.gvariant.mkInt32 24;
              cursor-theme = "Bibata-Modern-Ice";
              font-name = "Noto Sans 12";
              gtk-theme = "adw-gtk3-dark";
              icon-theme = "Papirus-Dark";
            };
          }
        ];
      };

      hj.xdg.config.files = {
        "gtk-3.0/settings.ini".text = toINI { Settings = gtk3Settings; };
        "gtk-4.0/settings.ini".text = toINI { Settings = gtkSettings; };

        "xsettingsd/xsettingsd.conf".text = ''
          Net/ThemeName "adw-gtk3-dark"
          Net/IconThemeName "Papirus-Dark"
          Gtk/CursorThemeName "Bibata-Modern-Ice"
          Net/SoundThemeName "default"
          Net/EnableEventSounds 0
          Net/EnableInputFeedbackSounds 0
          Xft/Antialias 1
          Xft/Hinting 1
          Xft/HintStyle "hintfull"
          Xft/RGBA "rgb"
        '';

        "Kvantum/kvantum.kvconfig".text = toINI {
          General = {
            theme = "KvGnomeDark";
          };
        };

        "qt6ct/qt6ct.conf".text = toINI qt6ctSettings;
      };
    };
}
