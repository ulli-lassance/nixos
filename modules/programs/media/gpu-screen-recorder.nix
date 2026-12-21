{
  flake.modules.nixos.gpu-screen-recorder = {
    programs.gpu-screen-recorder.ui.enable = true;

    # GSR owns the user-level autostart entry; order its generated unit after the tray.
    # this is its name after systemd xdg autostart generator.
    systemd.user.units."app-gpu\\x2dscreen\\x2drecorder\\x2dui@autostart.service" = {
      overrideStrategy = "asDropin";
      text = ''
        [Unit]
        After=tray.target
      '';
    };
  };
}
