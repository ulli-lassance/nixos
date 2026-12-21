{
  flake.modules.nixos.heroic = { config, pkgs, ... }: {
    imports = [
      ./_mangohud.nix
      ./_proton.nix
    ];

    environment.systemPackages = [
      (pkgs.heroic.override {
        extraPkgs = _: [
          config.settings.proton.mountPoint
          config.settings.mangohud.package
        ];
        extraBwrapArgs = [ config.settings.proton.bwrapArg ];
      })
    ];
  };
}
