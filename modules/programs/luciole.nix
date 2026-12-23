{
  flake.modules.nixos.luciole =
    { inputs, pkgs, ... }:
    let
      luciole = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      environment.systemPackages = [ luciole ];
      xdg.portal.extraPortals = [ luciole ];

      hj.xdg.mime-apps.default-applications."inode/directory" = "dev.noctalia.luciole.desktop";

      services.gvfs.enable = true;
    };
}
