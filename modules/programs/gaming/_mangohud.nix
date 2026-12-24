{ lib, pkgs, ... }:
let
  configFile = pkgs.writeText "MangoHud.conf" ''
    position=top-left
    cpu_stats
    cpu_temp
    gpu_stats
    gpu_temp
    ram
    vram
    fps
    fps_metrics=avg,0.01
    font_size=24
    gpu_core_clock
    gpu_mem_clock
    gpu_power
    gpu_text=GPU
    gpu_color=2E9762
    vulkan_driver
    cpu_text=CPU
    cpu_color=2E97CB
    ram_color=C26693
    vram_color=AD64C1
    wine_color=EB5B5B
    engine_color=EB5B5B
    cpu_mhz
    cpu_power
    display_server
    wine
    engine_version
    table_columns=3
    background_color=000000
    background_alpha=0.6
    text_color=FFFFFF
    no_display
    gpu_list=0
    frame_timing
    frametime_color=00FF00
    winesync
  '';
in
{
  options.settings.mangohud.package = lib.mkOption {
    type = lib.types.package;
    readOnly = true;
    description = "MangoHud with the shared configuration as its default.";
  };

  config.settings.mangohud.package = pkgs.symlinkJoin {
    name = "mangohud-configured";
    paths = [ pkgs.mangohud ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      rm "$out/bin/mangohud"
      # XIVLauncher's Default mode exports an empty inline config.
      # MangoHud only reads the file if the variable is unset or enables read_cfg.
      makeWrapper ${lib.getExe pkgs.mangohud} "$out/bin/mangohud" \
        --set-default MANGOHUD_CONFIGFILE ${configFile} \
        --run 'if [ -z "$MANGOHUD_CONFIG" ]; then unset MANGOHUD_CONFIG; fi'
    '';
    passthru = { inherit configFile; };
    meta = pkgs.mangohud.meta // {
      outputsToInstall = [ "out" ];
    };
  };
}
