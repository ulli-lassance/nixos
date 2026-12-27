{ config, lib }:
let
  inherit (config.networking.wg-quick) interfaces;
  inherit (config.settings.wireguard) clients gatewayInterface externalInterface;

  check = assertion: message: { inherit assertion message; };
  matches = pattern: value: builtins.match pattern value != null;
  isPort = port: port != null && port >= 1 && port <= 65535;

  isIPv4 =
    value:
    let
      octets = lib.splitString "." value;
      validOctet = octet: matches "0|[1-9][0-9]{0,2}" octet && lib.toInt octet <= 255;
    in
    builtins.length octets == 4 && lib.all validOctet octets;

  isIPv6 =
    value:
    let
      # An embedded IPv4 address counts as two groups. A single :: fills the missing groups.
      embedded = builtins.match "(.*:)([^:]*[.][^:]*)" value;
      hex = if embedded == null then value else builtins.head embedded + "0:0";
      parts = lib.splitString "::" hex;
      groups = lib.concatMap (part: lib.optionals (part != "") (lib.splitString ":" part)) parts;
      count = builtins.length groups;
    in
    (embedded == null || isIPv4 (builtins.elemAt embedded 1))
    && lib.all (matches "[0-9a-fA-F]{1,4}") groups
    && ((builtins.length parts == 1 && count == 8) || (builtins.length parts == 2 && count < 8));

  isIP = value: isIPv4 value || isIPv6 value;
  isCIDR =
    value:
    let
      parts = builtins.match "([^/]+)/(0|[1-9][0-9]{0,2})" value;
      address = builtins.head parts;
      prefix = lib.toInt (builtins.elemAt parts 1);
    in
    parts != null && ((isIPv4 address && prefix <= 32) || (isIPv6 address && prefix <= 128));

  isHostname =
    host:
    let
      name = lib.removeSuffix "." host;
      validLabel = matches "[a-zA-Z0-9]([a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?";
    in
    builtins.stringLength name <= 253
    && !matches "[0-9.]+" name
    && lib.all validLabel (lib.splitString "." name);

  isEndpoint =
    value:
    let
      parts = builtins.match "(.+):([0-9]{1,5})" value;
      host = builtins.head parts;
      ipv6 = builtins.match "[[](.+)[]]" host;
    in
    parts != null
    && isPort (lib.toIntBase10 (builtins.elemAt parts 1))
    && (isIPv4 host || isHostname host || (ipv6 != null && isIPv6 (builtins.head ipv6)));

  # A 32-byte key ends in one '='. The last base64 digit has two zero padding bits.
  isPublicKey = matches "[a-zA-Z0-9+/]{42}[AEIMQUYcgkosw048]=";

  isRoute = ip: isIP ip || isCIDR ip;
  peerChecks = label: peer: [
    (check (isPublicKey peer.publicKey) "${label}: publicKey must be a base64-encoded 32-byte WireGuard key.")
    (check (
      peer.endpoint == null || isEndpoint peer.endpoint
    ) "${label}: endpoint must be hostname:port, IPv4:port or [IPv6]:port, with port 1–65535.")
    (check (lib.all isRoute peer.allowedIPs) "${label}: allowedIPs must contain valid IP addresses or CIDR ranges.")
  ];

  clientChecks =
    name: client:
    let
      label = "WireGuard client '${name}'";
      isV6 = lib.hasInfix ":";
      hasFamily = ip: lib.any (addr: isV6 addr == isV6 ip) client.addresses;
      secretCheck =
        secret:
        check (builtins.hasAttr secret config.sops.secrets) "${label}: declare sops.secrets.${secret} for this profile.";
    in
    peerChecks label client
    ++ [
      (check (matches "[a-z][a-z0-9-]{0,14}" name) "${label}: use at most 15 lowercase letters, digits or hyphens, starting with a letter.")
      (check (!(builtins.hasAttr name interfaces)) "${label}: interface already used by wg-quick.")
      (check (lib.all isCIDR client.addresses) "${label}: addresses must be IP addresses with CIDR prefixes.")
      (check (lib.all isIP client.dns) "${label}: dns must contain IP addresses.")
      (check (lib.all hasFamily client.dns) "${label}: each DNS server needs a tunnel address of the same IP family.")
      (check (lib.all hasFamily client.allowedIPs) "${label}: each route in allowedIPs needs a tunnel address of the same IP family.")
      (secretCheck client.privateKeySecret)
    ]
    ++ lib.optional (client.presharedKeySecret != null) (secretCheck client.presharedKeySecret);

  gateway = interfaces.${gatewayInterface} or null;
  gatewayLabel = "WireGuard gateway '${gatewayInterface}'";
in
{
  clientAssertions = [
    (check config.networking.networkmanager.enable "WireGuard client profiles require NetworkManager.")
  ]
  ++ lib.concatLists (lib.mapAttrsToList clientChecks clients);

  gatewayAssertions = [
    (check (
      gateway != null
    ) "${gatewayLabel}: declare this interface in networking.wg-quick.interfaces.")
    (check (
      externalInterface != "" && externalInterface != gatewayInterface
    ) "${gatewayLabel}: NAT needs a nonempty externalInterface different from gatewayInterface.")
  ]
  ++ lib.optionals (gateway != null) (
    [
      (check (isPort gateway.listenPort) "${gatewayLabel}: set a fixed listenPort between 1 and 65535.")
    ]
    ++ lib.concatLists (
      lib.imap1 (index: peer: peerChecks "${gatewayLabel} peer ${toString index}" peer) gateway.peers
    )
  );

  # Avoid a firewall option type error masking the gateway assertion above.
  gatewayPorts = lib.optional (gateway != null && isPort gateway.listenPort) gateway.listenPort;
}
