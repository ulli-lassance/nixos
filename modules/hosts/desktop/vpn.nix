{ config, ... }:
let
  inherit (config.flake.modules.nixos) wireguard-client;
in
{
  flake.modules.nixos.desktop-vpn = { secretFiles, ... }: {
    imports = [ wireguard-client ];

    sops.secrets.desktop_protonvpn_wg_key1.sopsFile = secretFiles.wireguard;

    settings.wireguard.clients = {
      vpn-us-tx-107 = {
        # From [Interface].
        addresses = [
          "10.2.0.2/32"
          "2a07:b944::2:2/128"
        ];
        dns = [
          "10.2.0.1"
          "2a07:b944::2:1"
        ];
        privateKeySecret = "desktop_protonvpn_wg_key1";

        # From [Peer].
        publicKey = "szI+Wjh6ov2sg3Onxm1tkdSk/k8rRRYq8oPS3D91mH0=";
        endpoint = "146.70.217.98:51820";
        allowedIPs = [
          "0.0.0.0/0"
          "::/0"
        ];
        persistentKeepalive = 25;

        autoconnect = false;
      };
    };
  };
}
