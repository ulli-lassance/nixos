{
  lib,
  writeShellScriptBin,
  bash,
  coreutils,
  nix,
  xdgDirectory ? ".local/share/nxdg",
  defaultMode ? "persistent",
}:
writeShellScriptBin "nxdg" ''
  bash=${lib.getExe bash}
  coreutils=${lib.getBin coreutils}/bin
  nix=${lib.getExe nix}
  nixStore=${lib.getBin nix}/bin/nix-store
  xdgDirectory=${lib.escapeShellArg xdgDirectory}
  defaultMode=${lib.escapeShellArg defaultMode}

  ${builtins.readFile ./nxdg.sh}
''
