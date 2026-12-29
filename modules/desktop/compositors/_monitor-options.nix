{ config, lib, ... }:
let
  inherit (lib) mkOption types;
  monitors = config.settings.monitors;
  positiveNumber = types.addCheck types.number (value: value > 0);
in
{
  options.settings.monitors = mkOption {
    default = { };
    description = "Host monitor layout, keyed by a local name for each display.";
    type = types.attrsOf (
      types.submodule {
        options = {
          connector = mkOption {
            type = types.nullOr (types.strMatching "[a-zA-Z0-9_-]+");
            default = null;
            description = "Exact output connector name, useful for distinguishing identical monitors.";
          };
          make = mkOption {
            type = types.nullOr types.nonEmptyStr;
            default = null;
            description = "Monitor manufacturer as reported by the compositor.";
          };
          model = mkOption {
            type = types.nullOr types.nonEmptyStr;
            default = null;
            description = "Monitor model as reported by the compositor.";
          };
          width = mkOption {
            type = types.ints.positive;
            description = "Display mode width in physical pixels.";
          };
          height = mkOption {
            type = types.ints.positive;
            description = "Display mode height in physical pixels.";
          };
          refresh = mkOption {
            type = positiveNumber;
            default = 60;
            description = "Display mode refresh rate in Hz.";
          };
          x = mkOption {
            type = types.int;
            default = 0;
            description = "Horizontal position in logical pixels.";
          };
          y = mkOption {
            type = types.int;
            default = 0;
            description = "Vertical position in logical pixels.";
          };
          scale = mkOption {
            type = positiveNumber;
            default = 1;
            description = "Display scale factor.";
          };
          vrr = mkOption {
            type = types.bool;
            default = false;
            description = "Whether to enable variable refresh rate.";
          };
        };
      }
    );
  };

  config.assertions = lib.mapAttrsToList (name: monitor: {
    assertion = monitor.connector != null || (monitor.make != null && monitor.model != null);
    message = "settings.monitors.${name} must specify a connector or both make and model.";
  }) monitors;
}
