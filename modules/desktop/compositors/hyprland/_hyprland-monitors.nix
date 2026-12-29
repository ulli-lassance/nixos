{ config, lib, ... }:
let
  monitors = config.settings.monitors;
  renderMonitor = monitor: ''
    hl.monitor({
      output = "${monitor.connector}",
      mode = "${toString monitor.width}x${toString monitor.height}@${builtins.toJSON monitor.refresh}",
      position = "${toString monitor.x}x${toString monitor.y}",
      scale = ${builtins.toJSON monitor.scale},
      vrr = ${if monitor.vrr then "1" else "0"},
    })
  '';
in
{
  imports = [ ../_monitor-options.nix ];

  assertions = lib.mapAttrsToList (name: monitor: {
    assertion = monitor.connector != null;
    message = "Hyprland requires settings.monitors.${name}.connector to be set.";
  }) monitors;

  hj.xdg.config.files."hypr/monitors.lua".text = lib.concatStringsSep "\n" (
    map renderMonitor (lib.filter (monitor: monitor.connector != null) (lib.attrValues monitors))
  );
}
