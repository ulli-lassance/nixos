{ config, ... }:
let
  inherit (config.flake.modules.nixos) system-sops;
in
{
  flake.modules.nixos.wireguard-gateway =
    {
      config,
      pkgs,
      lib,
      secretFiles,
      ...
    }:
    {
      imports = [ system-sops ];

      options.settings.wireguard.externalInterface = lib.mkOption {
        type = lib.types.str;
        description = "Outgoing interface for NAT from wg0.";
      };

      config = {
        sops.secrets.wg_server_private_key = {
          owner = "root";
          sopsFile = secretFiles.wireguard;
        };

        networking = {
          nat = {
            enable = true;
            enableIPv6 = true;
            externalInterface = config.settings.wireguard.externalInterface;
            internalInterfaces = [ "wg0" ];
          };

          firewall = {
            trustedInterfaces = [ "wg0" ];
            allowedUDPPorts = [ config.networking.wg-quick.interfaces.wg0.listenPort ];
            checkReversePath = lib.mkForce "loose";
          };

          wg-quick.interfaces = {
            wg0.privateKeyFile = config.sops.secrets.wg_server_private_key.path;
          };
        };

        environment.systemPackages = with pkgs; [
          wireguard-tools
          qrencode
        ];
      };
    };
}
