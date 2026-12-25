{
  flake.modules.nixos.base = { lib, ... }: {
    environment.defaultPackages = lib.mkForce [ ];
    programs.nano.enable = lib.mkForce false;
    programs.command-not-found.enable = false;

    # cap journald logs
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
      };
    };

    documentation = {
      doc.enable = false;
      nixos.enable = false;
      dev.enable = false;
    };
  };
}
