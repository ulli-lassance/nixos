{
  flake.modules.nixos.luciole = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.luciole ];
    xdg.portal.extraPortals = [ pkgs.luciole ];

    hj.xdg.mime-apps.default-applications."inode/directory" = "dev.noctalia.luciole.desktop";

    services.gvfs.enable = true;
  };
}
