{
  config,
  lib,
  pkgs,
  ...
}:
let
  monitors = config.settings.monitors;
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
  ) (lib.filterAttrs (_: monitor: monitor.connector != null) monitors);
in
{
  imports = [ ../_monitor-options.nix ];

  assertions = lib.mapAttrsToList (name: monitor: {
    assertion = monitor.connector != null;
    message = "Umbriel requires settings.monitors.${name}.connector to be set.";
  }) monitors;

  hj.xdg.config.files."umbriel/monitors.toml".source =
    (pkgs.formats.toml { }).generate "umbriel-monitors.toml"
      {
        output = outputs;
      };
}
