{
  flake.modules.nixos.gpu-screen-recorder = { config, lib, ... }: {
    programs.gpu-screen-recorder = {
      enable = true;
      ui.enable = true;
    };

    systemd.user.services.gpu-screen-recorder-ui = {
      description = "GPU Screen Recorder UI";

      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [
        "graphical-session.target"
        "tray.target"
      ];

      serviceConfig = {
        ExecStart = "${lib.getExe config.programs.gpu-screen-recorder.ui.package} launch-daemon";
        Restart = "on-failure";
      };
    };
  };
}
