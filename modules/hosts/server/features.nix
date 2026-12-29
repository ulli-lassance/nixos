{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.server-features =
    { config, lib, ... }:
    let
      inherit (config.settings.user) home;
      tunnel = config.settings.wireguard.gateway.interface;
      tunnelAddress = lib.head config.networking.wg-quick.interfaces.${tunnel}.address;
      tunnelService = "wg-quick-${tunnel}.service";
    in
    {
      imports = with nixos; [
        ffmpeg
        containers
        samba
        sftp
        server-vpn

        beszel-agent
        ssh
        resolved
        avahi
      ];

      services.resolved.settings.Resolve.DNSOverTLS = "yes";

      settings.containers = {
        dataDirectory = "${home}/hd1/data";
        renderDevice = "/dev/dri";
        backup.destination = "${home}/ssd2/backup/containerVolumes";

        ingress = {
          domain = "lassance.net.br";
          tunnelId = "50c42027-0c5e-4f46-a660-58b37058c543";
          publicApps = [
            "immich"
            "jellyfin"
            "navidrome"
            "radicale"
            "vault"
          ];
        };

        ddnsUpdater.zoneId = "960b2eaed430da59562a035a0048b525";

        immich = {
          uploadDirectory = "${home}/hd1/immich";
          externalPhotos = "${home}/ssd2/pictures";
        };

        technitium.listenAddresses = [
          "192.168.15.3"
          # Listen to wireguard tunnel.
          (lib.head (lib.splitString "/" tunnelAddress))
        ];
      };

      # Both DNS listeners bind the WireGuard address.
      systemd.services = lib.genAttrs [ "podman-technitium" "nginx" ] (_: {
        wants = [ tunnelService ];
        after = [ tunnelService ];
      });
    };
}
