{
  flake.modules.nixos.heroic = { config, pkgs, ... }: {
    imports = [ ./_proton.nix ];

    environment.systemPackages = [
      (pkgs.heroic.override {
        extraPkgs = _: [ config.settings.proton.mountPoint ];
        extraBwrapArgs = [ config.settings.proton.bwrapArg ];
      })
    ];
  };
}
