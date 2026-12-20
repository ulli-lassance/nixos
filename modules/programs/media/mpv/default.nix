{
  flake.modules.nixos.mpv = { lib, pkgs, ... }: {
    environment.systemPackages = [
      (pkgs.mpv.override {
        scripts = [
          pkgs.mpvScripts.builtins.autoload
          pkgs.mpvScripts.memo
          pkgs.mpvScripts.thumbfast
          pkgs.mpvScripts.uosc
        ];
      })
    ];

    hj.xdg.mime-apps.default-applications = lib.genAttrs ([
      "audio/mpeg"
      "audio/flac"
      "audio/ogg"
      "audio/wav"
      "audio/x-vorbis+ogg"
      "audio/aac"
      "audio/mp4"
      "audio/x-flac"
      "audio/x-wav"
      "audio/x-mp3"
      "audio/mpegurl"

      "video/mp4"
      "video/x-matroska"
      "video/webm"
      "video/avi"
      "video/quicktime"
      "video/x-msvideo"
      "video/mpeg"
      "video/x-flv"
    ]) (_: "mpv.desktop");

    hj.xdg.config.files = {
      "mpv/mpv.conf".source = ./mpv.conf;
      "mpv/input.conf".source = ./input.conf;
      "mpv/script-opts/memo.conf".text = "timestamp_format=\n";
      "mpv/script-opts/thumbfast.conf".text = ''
        hwdec=yes
        network=yes
        spawn_first=yes
      '';
      "mpv/script-opts/uosc.conf".source = ./uosc.conf;
    };
  };
}
