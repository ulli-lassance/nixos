{ config, ... }:
let
  inherit (config.flake.modules.nixos) sops;
in
{
  flake.modules.nixos.wireguard-client =
    { config, lib, ... }:
    let
      inherit (lib) mkOption types;
      inherit (config.settings.wireguard) clients;
      validation = import ./_validation.nix { inherit config lib; };

      # SOPS renders one environment file per profile. NetworkManager-ensure-profiles
      # substitutes its variables into the keyfiles under /run.
      templateName = name: "wireguard-client-${name}.env";
      secretVar = name: kind: "WG_${lib.replaceStrings [ "-" ] [ "_" ] name}_${kind}";
      mkTemplate =
        name: client:
        lib.nameValuePair (templateName name) {
          content = ''
            ${secretVar name "PRIVATE_KEY"}=${config.sops.placeholder.${client.privateKeySecret}}
          ''
          + lib.optionalString (client.presharedKeySecret != null) ''
            ${secretVar name "PRESHARED_KEY"}=${config.sops.placeholder.${client.presharedKeySecret}}
          '';
          restartUnits = [ "NetworkManager-ensure-profiles.service" ];
        };

      # NetworkManager keyfiles use semicolon lists and numbered address entries.
      keyfileList = values: lib.concatMapStrings (value: "${value};") values;
      ipFamily = ip: if lib.hasInfix ":" ip then 6 else 4;
      withPrefix =
        ip:
        if lib.hasInfix "/" ip then
          ip
        else if ipFamily ip == 6 then
          "${ip}/128"
        else
          "${ip}/32";

      ipSettings =
        family: client:
        let
          matches = ip: ipFamily ip == family;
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
            dns-priority = client.dnsPriority;
          };

      mkProfile = name: client: {
        connection = {
          id = name;
          type = "wireguard";
          interface-name = name;
          inherit (client) autoconnect;
        };
        wireguard.private-key = "$" + secretVar name "PRIVATE_KEY";
        "wireguard-peer.${client.publicKey}" = {
          inherit (client) endpoint;
          allowed-ips = keyfileList (map withPrefix client.allowedIPs);
          persistent-keepalive = client.persistentKeepalive;
        }
        // lib.optionalAttrs (client.presharedKeySecret != null) {
          preshared-key = "$" + secretVar name "PRESHARED_KEY";
          preshared-key-flags = 0;
        };
        ipv4 = ipSettings 4 client;
        ipv6 = ipSettings 6 client;
      };
    in
    {
      imports = [ sops ];

      options.settings.wireguard.clients = mkOption {
        default = { };
        description = "WireGuard profiles, keyed by connection and interface name.";
        type = types.attrsOf (
          types.submodule {
            options = {
              autoconnect = mkOption {
                type = types.bool;
                default = false;
                description = "Whether NetworkManager should automatically activate this profile.";
              };

              # [Interface]
              addresses = mkOption {
                type = types.nonEmptyListOf types.str;
                description = "Tunnel addresses with CIDR prefixes.";
              };
              dns = mkOption {
                type = types.listOf types.str;
                default = [ ];
                description = "DNS server addresses to use while the tunnel is active.";
              };
              dnsPriority = mkOption {
                type = types.ints.s32;
                default = -50;
                description = ''
                  Negative priorities can exclude other connections' DNS servers.
                  Use 0 for NetworkManager's default priority.
                '';
              };
              privateKeySecret = mkOption {
                type = types.str;
                description = "Name of the SOPS secret containing the client private key.";
              };

              # [Peer]
              publicKey = mkOption {
                type = types.str;
                description = "The remote peer's WireGuard public key.";
              };
              endpoint = mkOption {
                type = types.str;
                description = "The remote peer's hostname or IP address and UDP port.";
              };
              allowedIPs = mkOption {
                type = types.nonEmptyListOf types.str;
                description = "CIDR ranges or individual IP addresses routed to the remote peer.";
              };
              presharedKeySecret = mkOption {
                type = types.nullOr types.str;
                default = null;
                description = "Name of the SOPS secret containing the optional preshared key.";
              };
              persistentKeepalive = mkOption {
                type = types.ints.between 0 65535;
                default = 0;
                description = "Seconds between keepalives; zero disables them.";
              };
            };
          }
        );
      };

      config = lib.mkIf (clients != { }) {
        assertions = validation.clientAssertions;
        sops.templates = lib.mapAttrs' mkTemplate clients;

        networking.networkmanager.ensureProfiles = {
          profiles = lib.mapAttrs mkProfile clients;
          environmentFiles = lib.mapAttrsToList (
            name: _: config.sops.templates.${templateName name}.path
          ) clients;
        };

        systemd.services.NetworkManager-ensure-profiles = lib.mkIf config.sops.useSystemdActivation {
          requires = [ "sops-install-secrets.service" ];
          after = [ "sops-install-secrets.service" ];
        };
      };
    };
}
