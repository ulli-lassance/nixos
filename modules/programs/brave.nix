{
  flake.modules.nixos.brave = { lib, pkgs, ... }: {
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

    hj.xdg.mime-apps.default-applications = lib.genAttrs [
      "x-scheme-handler/http"
      "x-scheme-handler/https"
      "x-scheme-handler/chrome"
      "x-scheme-handler/chromium"
      "text/html"
      "application/x-extension-htm"
      "application/x-extension-html"
      "application/x-extension-shtml"
      "application/xhtml+xml"
      "application/x-extension-xhtml"
      "application/x-extension-xht"
    ] (_: "brave-browser.desktop");
  };
}
