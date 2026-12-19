{
  flake.modules.nixos.system-journald = { ... }: {
    services.journald = {
      settings.Journal = {
        SystemMaxUse = "500M";
        SystemMaxFileSize = "50M";
        MaxRetentionSec = "7days";
      };
    };
  };
}
