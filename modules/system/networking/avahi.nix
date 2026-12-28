{
  flake.modules.nixos.avahi =
    { config, lib, ... }:
    {
      services.avahi = {
        enable = true;
        openFirewall = true;
        nssmdns4 = true;
        nssmdns6 = config.networking.enableIPv6;

        settings.publish = {
          disable-publishing = lib.mkDefault false;
          publish-addresses = lib.mkDefault true;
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
