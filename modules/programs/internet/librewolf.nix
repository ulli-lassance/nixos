{
  flake.modules.nixos.librewolf =
    { lib, pkgs, ... }:
    let
      addon = slug: {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
      };
    in
    {
      programs.firefox = {
        enable = true;

        package = pkgs.librewolf.override {
          extraPolicies.ExtensionSettings = {
            "{446900e4-71c2-419f-a6a7-df9c091e268b}" = addon "bitwarden-password-manager";
            "vpn@proton.ch" = addon "proton-vpn-firefox-extension";
            "sponsorBlocker@ajay.app" = addon "sponsorblock";
            "en-US@dictionaries.addons.mozilla.org" = addon "united-states-english-spellche";
            "pt-BR@dictionaries.addons.mozilla.org" = addon "corretor";
          };
        };

        autoConfig = ''
          // Switch from RFP to granular protection so sites can follow the system theme
          defaultPref("privacy.resistFingerprinting", false);
          defaultPref("privacy.fingerprintingProtection", true);
          defaultPref("privacy.fingerprintingProtection.overrides", "+AllTargets,-CSSPrefersColorScheme");

          // Restore the session and use a blank page for Home and new tabs
          lockPref("browser.startup.page", 3);
          lockPref("browser.startup.homepage", "about:blank");
          lockPref("browser.newtabpage.enabled", false);
          lockPref("browser.toolbars.bookmarks.visibility", "never");
          lockPref("permissions.default.desktop-notification", 2);

          // Disable password manager and autofill
          lockPref("signon.rememberSignons", false);
          lockPref("signon.autofillForms", false);
          lockPref("extensions.formautofill.addresses.enabled", false);
          lockPref("extensions.formautofill.creditCards.enabled", false);

          // Picture-in-Picture settings
          defaultPref("media.videocontrols.picture-in-picture.enabled", true);
          defaultPref("media.videocontrols.picture-in-picture.video-toggle.enabled", true);
          defaultPref("media.videocontrols.picture-in-picture.enable-when-switching-tabs.enabled", true);

          // misc
          defaultPref("accessibility.force_disabled", 1);
          defaultPref("privacy.sanitize.sanitizeOnShutdown", false);
          // defaultPref("sidebar.verticalTabs", true);
          defaultPref("spellchecker.dictionary", "en-US,pt-BR");
        '';
      };

      hj.xdg.mime-apps.default-applications = lib.genAttrs [
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "text/html"
        "application/xhtml+xml"
        "application/x-extension-htm"
        "application/x-extension-html"
        "application/x-extension-shtml"
        "application/x-extension-xhtml"
        "application/x-extension-xht"
      ] (_: "librewolf.desktop");
    };
}
