{
  flake.modules.nixos.gpu-screen-recorder = {
    programs.gpu-screen-recorder.ui.enable = true;

    environment.etc."xdg/autostart/gpu-screen-recorder-ui.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=GPU Screen Recorder
      Icon=gpu-screen-recorder
      Exec=/run/current-system/sw/bin/gsr-ui launch-daemon
      Terminal=false
    '';

    systemd.user.units."app-gpu\\x2dscreen\\x2drecorder\\x2dui@autostart.service" = {
      overrideStrategy = "asDropin";
      text = ''
        [Unit]
        After=tray.target
      '';
    };
  };
}
