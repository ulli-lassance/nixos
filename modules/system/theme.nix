{
  flake.modules.nixos.theme =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      gtkTheme = "adw-gtk3-dark";
      iconTheme = "Papirus-Dark";
      cursorTheme = "Bibata-Modern-Ice";
      cursorSize = 24;
      fontFamily = "Noto Sans";
      fontSize = 12;
      fontName = "${fontFamily} ${toString fontSize}";
      qtFont = family: ''"${family},${toString fontSize},-1,5,400,0,0,0,0,0,0,0,0,0,0,1,Regular,0,0"'';

      gtkSettings = {
        gtk-theme-name = gtkTheme;
        gtk-icon-theme-name = iconTheme;
        gtk-font-name = fontName;
        gtk-cursor-theme-name = cursorTheme;
        gtk-cursor-theme-size = cursorSize;
        gtk-sound-theme-name = "default";
        gtk-error-bell = 0;
      };

      gtk3Settings = gtkSettings // {
        gtk-application-prefer-dark-theme = 1;
        gtk-toolbar-style = "GTK_TOOLBAR_ICONS";
        gtk-toolbar-icon-size = "GTK_ICON_SIZE_LARGE_TOOLBAR";
        gtk-button-images = 0;
        gtk-menu-images = 0;
        gtk-enable-event-sounds = 0;
        gtk-enable-input-feedback-sounds = 0;
        gtk-xft-antialias = 1;
        gtk-xft-hinting = 1;
        gtk-xft-hintstyle = "hintfull";
        gtk-xft-rgba = "rgb";
      };

      gtk4Settings = gtkSettings // {
        gtk-interface-color-scheme = "dark";
      };

      qt6ctSettings = {
        Appearance = {
          # qt6ct saves the style's palette here when applying “Style colors”.
          color_scheme_path = "${config.hj.xdg.config.directory}/qt6ct/style-colors.conf";
          custom_palette = true;
          icon_theme = iconTheme;
          standard_dialogs = "xdgdesktopportal";
          style = "kvantum";
        };

        Fonts = {
          fixed = qtFont "JetBrainsMono Nerd Font";
          general = qtFont fontFamily;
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

      qt.enable = true;

      environment.sessionVariables = {
        QT_QPA_PLATFORMTHEME = "qt6ct";
        XCURSOR_THEME = cursorTheme;
        XCURSOR_SIZE = toString cursorSize;
      };

      xdg.icons.fallbackCursorThemes = [ cursorTheme ];

      programs.dconf = {
        enable = true;
        profiles.user.databases = [
          {
            settings."org/gnome/desktop/interface" = {
              color-scheme = "prefer-dark";
              cursor-size = lib.gvariant.mkInt32 cursorSize;
              cursor-theme = cursorTheme;
              font-name = fontName;
              gtk-theme = gtkTheme;
              icon-theme = iconTheme;
            };
          }
        ];
      };

      hj.xdg.config.files = {
        "gtk-3.0/settings.ini".text = toINI { Settings = gtk3Settings; };
        "gtk-4.0/settings.ini".text = toINI { Settings = gtk4Settings; };

        # For sessions using xsettingsd.
        "xsettingsd/xsettingsd.conf".text = ''
          Net/ThemeName "${gtkTheme}"
          Net/IconThemeName "${iconTheme}"
          Gtk/FontName "${fontName}"
          Gtk/CursorThemeName "${cursorTheme}"
          Gtk/CursorThemeSize ${toString cursorSize}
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
