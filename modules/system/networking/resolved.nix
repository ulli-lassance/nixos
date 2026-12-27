{
  flake.modules.nixos.resolved =
    { lib, ... }:
    {
      services.resolved = {
        enable = true;

        settings.Resolve = {
          Cache = "yes";
          LLMNR = "no";
          MulticastDNS = lib.mkDefault "yes";
          DNSSEC = "no";
          DNSOverTLS = "no";
        };
      };

      # multicastDNS port
      networking.firewall.allowedUDPPorts = [ 5353 ];
    };
}
