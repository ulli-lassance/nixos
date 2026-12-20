{
  flake.modules.nixos.brave = { pkgs, ... }: {
    programs.brave = {
      enable = true;
      package = pkgs.brave;

      extensions = [
        "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
        "jplgfhpmjnbigmhklmmbgecoobifkmpa" # Proton VPN
        "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
        "nffaoalbilbmmfgbnbgppjihopabppdk" # Video Speed Controller
      ];

      policies = {
        # Rewards, VPN, Wallet, Tor, and crypto features
        BraveRewardsDisabled = true;
        BraveVPNDisabled = true;
        BraveWalletDisabled = true;
        TorDisabled = true;

        # Analytics and telemetry
        BraveP3AEnabled = false;
        BraveStatsPingEnabled = false;
        BraveWebDiscoveryEnabled = false;
        MetricsReportingEnabled = false;
        UrlKeyedAnonymizedDataCollectionEnabled = false;

        # Extra features
        BraveAIChatEnabled = false;
        BraveLocalAIEnabled = false;
        BraveNewsDisabled = true;
        BravePlaylistEnabled = false;
        BraveSpeedreaderEnabled = false;
        BraveTalkDisabled = true;
        BraveWaybackMachineEnabled = false;
        EmailAliasesEnabled = false;
        PsstEnabled = false;

        # Keep Brave's privacy protections enabled
        BraveDeAmpEnabled = true;
        BraveDebouncingEnabled = true;
        BraveGlobalPrivacyControlEnabled = true;
        BraveReduceLanguageEnabled = true;
        BraveTrackingQueryParametersFilteringEnabled = true;
      };
    };
  };
}
