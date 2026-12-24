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


      # if using the flake package
      nix.settings = {
        extra-substituters = [ "https://noctalia.cachix.org" ];
        extra-trusted-public-keys = [
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];
      };
    };
}
