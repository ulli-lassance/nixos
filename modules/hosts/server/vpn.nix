{ config, ... }:
let
  inherit (config.flake.modules.nixos) sops wireguard-gateway;
  tunnel = "wg0";
in
{
  flake.modules.nixos.server-vpn = { config, secretFiles, ... }: {
    imports = [
      sops
      wireguard-gateway
    ];

    settings.wireguard.gateway = {
      interface = tunnel;
      uplink = "enp1s0";
    };

    sops.secrets.wg_server_private_key = {
      owner = "root";
      sopsFile = secretFiles.wireguard;
    };

    networking.wg-quick.interfaces.${tunnel} = {
      address = [ "10.100.0.1/24" ];
      listenPort = 51820;
      privateKeyFile = config.sops.secrets.wg_server_private_key.path;
      peers = [
        {
          # iphone
          publicKey = "TPLeVbp3qn/JVuesGtTAzrciFTsINAv2nT4DqqEexE4=";
          allowedIPs = [ "10.100.0.2/32" ];
          persistentKeepalive = 25;
        }
      ];
    };
  };
}
