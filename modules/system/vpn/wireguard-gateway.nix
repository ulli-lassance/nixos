{
  flake.modules.nixos.wireguard-gateway =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (config.settings.wireguard) externalInterface gatewayInterface;
      validation = import ./_validation.nix { inherit config lib; };
    in
    {
      options.settings.wireguard = {
        gatewayInterface = lib.mkOption {
          type = lib.types.str;
          description = "Name of the wg-quick interface to use as the VPN gateway.";
        };
        externalInterface = lib.mkOption {
          type = lib.types.str;
          description = "Outgoing interface for NAT from the VPN gateway.";
        };
      };

      config = {
        assertions = validation.gatewayAssertions;

        networking = {
          nat = {
            enable = true;
            enableIPv6 = true;
            inherit externalInterface;
            internalInterfaces = [ gatewayInterface ];
          };

          firewall = {
            trustedInterfaces = [ gatewayInterface ];
            allowedUDPPorts = validation.gatewayPorts;
            checkReversePath = lib.mkForce "loose";
          };
        };

        environment.systemPackages = with pkgs; [
          wireguard-tools
          qrencode
        ];
      };
    };
}
