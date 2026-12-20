{
  flake.modules.nixos.base-journald = { ... }: {
    # cap journald logs
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
        SystemMaxFileSize = "50M";
        MaxRetentionSec = "7days";
      };
    };
  };
}
