{
  flake.modules.nixos.resolved =
    { config, lib, ... }:
    {
      networking.nameservers = lib.mkDefault [
        "1.1.1.1"
        "1.0.0.1"
      ];

      services.resolved = {
        enable = true;

        settings.Resolve = {
          Cache = "yes";
          LLMNR = "no";
          MulticastDNS = lib.mkDefault "yes";
          DNSSEC = "no";
          DNSOverTLS = lib.mkDefault "yes";
        };
      };

      # Avahi opens this port itself when it handles mDNS.
      networking.firewall.allowedUDPPorts = lib.mkIf (lib.elem
        config.services.resolved.settings.Resolve.MulticastDNS
        [
          "yes"
          "resolve"
          true
        ]
      ) [ 5353 ];
    };
}
