{
  flake.modules.nixos.brave = { lib, pkgs, ... }: {
    programs.brave = {
      enable = true;
      package = pkgs.brave.override {
        commandLineArgs = "--no-first-run";
      };

      extensions = [
        "nngceckbapebfimnlniiiahkandclblb" # Bitwarden
        "jplgfhpmjnbigmhklmmbgecoobifkmpa" # Proton VPN
        "mnjggcdmjocbbbhaepdhchncahnbgone" # SponsorBlock
        "nffaoalbilbmmfgbnbgppjihopabppdk" # Video Speed Controller
      ];

      policies = {
        # Restore the session and use a blank page for Home and new tabs
        RestoreOnStartup = 1;
        HomepageIsNewTabPage = true;
        NewTabPageLocation = "about:blank";

        # Browser preferences
        BookmarkBarEnabled = false;
        DefaultBrowserSettingEnabled = false;
        DefaultNotificationsSetting = 2;
        BackgroundModeEnabled = false;

        # Disable password manager and autofill
        PasswordManagerEnabled = false;
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;

        # Spellcheck
        SpellcheckEnabled = true;
        SpellcheckLanguage = [
          "en-US"
          "pt-BR"
        ];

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

        # Extra anti-features
        BraveAIChatEnabled = false;
        BraveLocalAIEnabled = false;
        BraveNewsDisabled = true;
        BravePlaylistEnabled = false;
        BraveSpeedreaderEnabled = false;
        BraveTalkDisabled = true;
        BraveWaybackMachineEnabled = false;
        EmailAliasesEnabled = false;
        PsstEnabled = false;

        # Keep privacy stuff enabled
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
