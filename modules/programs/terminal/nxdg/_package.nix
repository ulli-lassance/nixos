{
  lib,
  writeShellScriptBin,
  bash,
  coreutils,
  nix,
  runCommandCC,
  xdgDirectory ? ".local/share/nxdg",
  defaultMode ? "persistent",
}:
let
  waitTree = runCommandCC "nxdg-wait-tree" { } ''
    mkdir -p "$out/bin"
    $CC -Wall -Wextra -O2 ${./wait-tree.c} -o "$out/bin/nxdg-wait-tree"
  '';
in
writeShellScriptBin "nxdg" ''
  bash=${lib.getExe bash}
  coreutils=${lib.getBin coreutils}/bin
  nix=${lib.getExe nix}
  waitTree=${waitTree}/bin/nxdg-wait-tree
  nixStore=${lib.getBin nix}/bin/nix-store
  xdgDirectory=${lib.escapeShellArg xdgDirectory}
  defaultMode=${lib.escapeShellArg defaultMode}

  ${builtins.readFile ./nxdg.sh}
''
