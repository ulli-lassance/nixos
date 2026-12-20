{ lib }:
dir:
builtins.filter (
  path:
  let
    pathStr = toString path;
  in
  lib.hasSuffix ".nix" pathStr && !lib.hasInfix "/_" pathStr
) (lib.filesystem.listFilesRecursive dir)
