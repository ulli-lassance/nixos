{
  flake.modules.nixos.base-journald = { ... }: {
    # cap journald logs
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
      };
    };
  };
}
