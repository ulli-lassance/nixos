{ config, ... }:
{
  flake.modules.nixos.server-vpn = {
    imports = [ config.flake.modules.nixos.wireguard-gateway ];
    settings.wireguard.externalInterface = "enp1s0";

    networking.wg-quick.interfaces.wg0 = {
      address = [ "10.100.0.1/24" ];
      listenPort = 51820;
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
