{
  flake.modules.nixos.mpv = { pkgs, ... }: {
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
