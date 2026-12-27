{
  flake.modules.nixos.avahi =
    { config, lib, ... }:
    let
      hasServiceFiles = config.services.avahi.extraServiceFiles != { };
    in
    {
      services.avahi = {
        enable = true;
        openFirewall = true;
        nssmdns4 = true;
        nssmdns6 = config.networking.enableIPv6;

        # DNS-SD service targets need mDNS address records.
        settings.publish = {
          disable-publishing = lib.mkDefault (!hasServiceFiles);
          publish-addresses = lib.mkDefault hasServiceFiles;
        };
      };

      # Changes behind /etc symlinks can escape Avahi's directory watch.
      systemd.services.avahi-daemon.restartTriggers = lib.mkIf config.services.avahi.enable (
        lib.mapAttrsToList (
          name: _: config.environment.etc."avahi/services/${name}.service".source
        ) config.services.avahi.extraServiceFiles
      );

      services.resolved.settings.Resolve.MulticastDNS = lib.mkIf (
        config.services.avahi.enable && config.services.resolved.enable
      ) "no";
    };
}
