{
  # relatively minimal plasma desktop mostly for vms
  flake.modules.nixos.plasma =
    {
      pkgs,
      ...
    }:
    let
      darkModeAutostart = pkgs.makeDesktopItem {
        name = "plasma-dark-mode";
        desktopName = "Plasma Dark Mode";
        exec = pkgs.writeShellScript "plasma-dark-mode" ''
          plasma-apply-lookandfeel -a org.kde.breezedark.desktop
          plasma-apply-desktoptheme breeze-dark
        '';
        extraConfig."X-KDE-autostart-condition" = "ksmserver";
      };
    in
    {
      services = {
        desktopManager.plasma6.enable = true;
        displayManager.plasma-login-manager.enable = true;
        displayManager.defaultSession = "plasma";
        orca.enable = false;
        speechd.enable = false;
      };

      programs.kde-pim.enable = false;

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        plasma-browser-integration
        elisa
        gwenview
        okular
        kate
        khelpcenter
        spectacle
        krdp
        dolphin-plugins
        discover
        qrca
      ];

      environment.etc."xdg/autostart/plasma-dark-mode.desktop".source =
        "${darkModeAutostart}/share/applications/plasma-dark-mode.desktop";
    };
}
