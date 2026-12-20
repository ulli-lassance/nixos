{
  flake.modules.nixos.resolved = {
    services.resolved = {
      enable = true;

      settings.Resolve = {
        Cache = "yes";
        LLMNR = "no";
        MulticastDNS = "yes";
        DNSSEC = "no";
        DNSOverTLS = "no";
      };
    };

    # multicastDNS port
    networking.firewall.allowedUDPPorts = [ 5353 ];
  };
}
