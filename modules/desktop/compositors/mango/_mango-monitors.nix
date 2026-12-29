{ config, lib, ... }:
let
  monitorRule =
    monitor:
    "monitor_rule="
    + lib.concatStringsSep "," (
      lib.optional (monitor.connector != null) "name:^${monitor.connector}$"
      ++ lib.optional (monitor.make != null) "make:${monitor.make}"
      ++ lib.optional (monitor.model != null) "model:${monitor.model}"
      ++ [
        "width:${toString monitor.width}"
        "height:${toString monitor.height}"
        "refresh:${builtins.toJSON monitor.refresh}"
        "x:${toString monitor.x}"
        "y:${toString monitor.y}"
        "scale:${builtins.toJSON monitor.scale}"
        "vrr:${if monitor.vrr then "1" else "0"}"
      ]
    );
in
{
  imports = [ ../_monitor-options.nix ];

  hj.xdg.config.files."mango/monitors.conf".text = lib.concatLines (
    map monitorRule (lib.attrValues config.settings.monitors)
  );
}
