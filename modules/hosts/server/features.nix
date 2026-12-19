{ config, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos.server-features =
    { config, lib, ... }:
    let
      inherit (config.settings.user) home;
    in
    {
      imports = with nixos; [
        containers
        server-hardware
        graphics-intel
        samba
        server-vpn
        # i2pd
        beszel-agent
        ssh
        resolved
      ];

      settings.containers = {
        dataDirectory = "${home}/hd1/data";
        renderDevice = "/dev/dri";
        backup.destination = "${home}/ssd2/backup/containerVolumes";

        ingress = {
          domain = "lassance.net.br";
          tunnelId = "50c42027-0c5e-4f46-a660-58b37058c543";
        };

        ddnsUpdater.zoneId = "960b2eaed430da59562a035a0048b525";

        immich = {
          uploadDirectory = "${home}/hd1/immich";
          externalPhotos = "${home}/ssd2/pictures";
        };

        technitium.listenAddresses = [
          "192.168.15.3"
          (lib.head (lib.splitString "/" (lib.head config.networking.wg-quick.interfaces.wg0.address)))
        ];
      };

      systemd.services.podman-technitium = {
        wants = [ "wg-quick-wg0.service" ];
        after = [ "wg-quick-wg0.service" ];
      };
    };
}
