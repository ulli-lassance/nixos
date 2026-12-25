{
  lib,
  makeWrapper,
  mangohud,
  symlinkJoin,
}:
let
  configFile = ./MangoHud.conf;
in
symlinkJoin {
  name = "mangohud-configured";
  paths = [ mangohud ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    rm "$out/bin/mangohud"
    # XIVLauncher's Default mode exports an empty inline config.
    # MangoHud only reads the file if the variable is unset or enables read_cfg.
    makeWrapper ${lib.getExe mangohud} "$out/bin/mangohud" \
      --set-default MANGOHUD_CONFIGFILE ${configFile} \
      --run 'if [ -z "$MANGOHUD_CONFIG" ]; then unset MANGOHUD_CONFIG; fi'
  '';
  passthru = { inherit configFile; };
  meta = mangohud.meta // {
    outputsToInstall = [ "out" ];
  };
}
