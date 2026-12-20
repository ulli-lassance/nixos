{
  flake.modules.nixos.discord = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.vesktop ];

    hj.xdg.mime-apps.default-applications."x-scheme-handler/discord" = "vesktop.desktop";

    hj.xdg.config.files."vesktop/settings/quickCss.css" = {
      text = ''
        @import url(https://allpurposemat.codeberg.page/Disblock-Origin/DisblockOrigin.theme.css);
      '';
    };
  };
}
