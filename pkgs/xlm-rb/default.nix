{
  lib,
  stdenv,
  stdenvNoCC,
  autoPatchelfHook,
  fetchurl,
  writeShellScript,
  coreutils,
}:

let
  launchScript = writeShellScript "xlm-rb" ''
    # Steam calls XLM twice; only the other verb should start the launcher.
    if [[ "$1" == run ]]; then
      exec ${coreutils}/bin/sleep 1
    fi

    data_home="''${XDG_DATA_HOME:-$HOME/.local/share}"
    install_dir="$data_home/xlm-rb"
    # export XL_USERDIR="$data_home/dev.goats.xivlauncher"
    # export XL_MAKE_SYMLINK=0
    export PATH="$PATH:$install_dir"

    # XLM's Steam script receives extra launch arguments in its fourth argument.
    read -r -a launch_args <<< "''${4-}"
    exec "$(${coreutils}/bin/dirname -- "$0")/xlm" --xlm-updater-disable launch \
      --run-as-steam-compat-tool=true \
      --xlcore-repo-owner rankynbass \
      --xlcore-repo-name XIVLauncher.Core \
      --install-directory "$install_dir" \
      "''${launch_args[@]}"
  '';
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "xlm-rb";
  version = "0.4.0";

  src = fetchurl {
    url = "https://github.com/Blooym/xlm/releases/download/v${finalAttrs.version}/xlm-x86_64-unknown-linux-gnu";
    hash = "sha256-uDn2M7WuTOplNG5RoNidXCz26T4/wfRt510+MIFihpE=";
  };

  outputs = [
    "out"
    "steamcompattool"
  ];
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/libexec/xlm"
    mkdir -p "$steamcompattool"
    ln -s "$out/libexec/xlm" "$steamcompattool/xlm"
    install -m755 ${launchScript} "$steamcompattool/xlm.sh"

    cat > "$steamcompattool/compatibilitytool.vdf" <<'EOF'
    "compatibilitytools"
    {
      "compat_tools"
      {
        "xlm-rb"
        {
          "install_path" "."
          "display_name" "XLCore-RB [XLM]"
          "from_oslist" "windows"
          "to_oslist" "linux"
        }
      }
    }
    EOF

    cat > "$steamcompattool/toolmanifest.vdf" <<'EOF'
    "manifest"
    {
      "version" "2"
      "commandline" "/xlm.sh %verb%"
      "use_sessions" "1"
      "compatmanager_layer_name" "xlm-rb"
    }
    EOF

    runHook postInstall
  '';

  meta = {
    description = "XIVLauncher-RB as a Steam compatibility tool using XLM";
    homepage = "https://github.com/Blooym/xlm";
    license = lib.licenses.agpl3Only;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
