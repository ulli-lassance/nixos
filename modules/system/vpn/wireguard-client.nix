{ config, ... }:
let
  inherit (config.flake.modules.nixos) base-sops;
in
{
  flake.modules.nixos.wireguard-client =
    { config, lib, ... }:
    let
      inherit (config.settings.wireguard) clients;
      profileService = "NetworkManager-ensure-profiles.service";
      templateName = name: "wireguard-client-${name}.env";
      secretVar = name: kind: "WG_${lib.replaceStrings [ "-" ] [ "_" ] name}_${kind}";
      keyfileList = values: lib.concatMapStrings (value: "${value};") values;
      ipSettings =
        family: client:
        let
          matches = value: (lib.hasInfix ":" value) == (family == 6);
          addresses = builtins.filter matches client.addresses;
          dns = builtins.filter matches client.dns;
        in
        if addresses == [ ] then
          { method = "disabled"; }
        else
          {
            method = "manual";
          }
          // lib.listToAttrs (
            lib.imap1 (index: address: lib.nameValuePair "address${toString index}" address) addresses
          )
          // lib.optionalAttrs (dns != [ ]) {
            dns = keyfileList dns;
            dns-priority = -50;
          };
    in
    {
      imports = [ base-sops ];

      options.settings.wireguard.clients = lib.mkOption {
        default = { };
        description = "WireGuard profiles, keyed by connection and interface name.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              autoconnect = lib.mkOption {
                type = lib.types.bool;
                default = false;
                description = "Whether NetworkManager should automatically activate this profile.";
              };
              addresses = lib.mkOption {
                type = lib.types.nonEmptyListOf lib.types.str;
                description = "Tunnel addresses with CIDR prefixes from the WireGuard Interface section.";
              };
              dns = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "DNS server addresses to prefer while the tunnel is active.";
              };
              privateKeySecret = lib.mkOption {
                type = lib.types.str;
                description = "Name of the SOPS secret containing the client private key.";
              };
              publicKey = lib.mkOption {
                type = lib.types.str;
                description = "The remote peer's WireGuard public key.";
              };
              endpoint = lib.mkOption {
                type = lib.types.str;
                description = "The remote peer's endpoint, including its UDP port.";
              };
              allowedIPs = lib.mkOption {
                type = lib.types.nonEmptyListOf lib.types.str;
                description = "CIDR ranges routed to the remote peer.";
              };
              presharedKeySecret = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Name of the SOPS secret containing the optional preshared key.";
              };
              persistentKeepalive = lib.mkOption {
                type = lib.types.ints.between 0 65535;
                default = 0;
                description = "Seconds between keepalives; zero disables them.";
              };
            };
          }
        );
      };

      config = lib.mkIf (clients != { }) {
        assertions = [
          {
            assertion = config.networking.networkmanager.enable;
            message = "WireGuard client profiles require NetworkManager.";
          }
        ]
        ++ lib.mapAttrsToList (name: _: {
          assertion = builtins.match "[a-z][a-z0-9-]{0,14}" name != null;
          message = "WireGuard client name '${name}' must start with a lowercase letter and contain at most 15 lowercase letters, digits, or hyphens.";
        }) clients;

        sops.templates = lib.mapAttrs' (
          name: client:
          lib.nameValuePair (templateName name) {
            content = ''
              ${secretVar name "PRIVATE_KEY"}=${config.sops.placeholder.${client.privateKeySecret}}
            ''
            + lib.optionalString (client.presharedKeySecret != null) ''
              ${secretVar name "PRESHARED_KEY"}=${config.sops.placeholder.${client.presharedKeySecret}}
            '';
            restartUnits = [ profileService ];
          }
        ) clients;

        networking.networkmanager.ensureProfiles = {
          environmentFiles = lib.mapAttrsToList (
            name: _: config.sops.templates.${templateName name}.path
          ) clients;
          profiles = lib.mapAttrs (name: client: {
            connection = {
              id = name;
              type = "wireguard";
              interface-name = name;
              inherit (client) autoconnect;
            };
            wireguard.private-key = "$" + secretVar name "PRIVATE_KEY";
            "wireguard-peer.${client.publicKey}" = {
              inherit (client) endpoint;
              allowed-ips = keyfileList client.allowedIPs;
              persistent-keepalive = client.persistentKeepalive;
            }
            // lib.optionalAttrs (client.presharedKeySecret != null) {
              preshared-key = "$" + secretVar name "PRESHARED_KEY";
              preshared-key-flags = 0;
            };
            ipv4 = ipSettings 4 client;
            ipv6 = ipSettings 6 client;
          }) clients;
        };

        systemd.services.NetworkManager-ensure-profiles = lib.mkIf config.sops.useSystemdActivation {
          requires = [ "sops-install-secrets.service" ];
          after = [ "sops-install-secrets.service" ];
        };
      };
    };
}
