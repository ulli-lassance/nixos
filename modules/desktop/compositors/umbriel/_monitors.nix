{
  config,
  lib,
  pkgs,
  ...
}:
let
  outputs = lib.mapAttrs' (
    _: monitor:
    lib.nameValuePair monitor.connector {
      mode = "${toString monitor.width}x${toString monitor.height}@${builtins.toJSON monitor.refresh}";
      position = [
        monitor.x
        monitor.y
      ];
      inherit (monitor) scale;
      vrr = if monitor.vrr then "always" else "disabled";
      workspaces = 5;
      cyclic_workspaces = true;
    }
  ) (lib.filterAttrs (_: monitor: monitor.connector != null) config.settings.monitors);
in
{
  imports = [ ../_monitors.nix ];

  hj.xdg.config.files."umbriel/monitors.toml".source =
    (pkgs.formats.toml { }).generate "umbriel-monitors.toml"
      {
        output = outputs;
      };
}
