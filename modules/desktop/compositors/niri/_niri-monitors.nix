{ config, lib, ... }:
let
  monitors = config.settings.monitors;
  renderOutput = monitor: ''
    output "${monitor.connector}" {
      mode "${toString monitor.width}x${toString monitor.height}@${builtins.toJSON monitor.refresh}"
      scale ${builtins.toJSON monitor.scale}
      position x=${toString monitor.x} y=${toString monitor.y}${lib.optionalString monitor.vrr "\n  variable-refresh-rate"}
    }
  '';
in
{
  imports = [ ../_monitor-options.nix ];

  assertions = lib.mapAttrsToList (name: monitor: {
    assertion = monitor.connector != null;
    message = "Niri requires settings.monitors.${name}.connector to be set.";
  }) monitors;

  hj.xdg.config.files."niri/monitors.kdl".text = lib.concatStringsSep "\n" (
    map renderOutput (lib.filter (monitor: monitor.connector != null) (lib.attrValues monitors))
  );
}
