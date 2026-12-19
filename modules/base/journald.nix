{
  flake.modules.nixos.base-journald = { ... }: {
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
        SystemMaxFileSize = "50M";
        MaxRetentionSec = "7days";
      };
    };
  };
}
