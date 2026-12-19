{
  flake.modules.nixos.tuned = { pkgs, ... }: {
    services.tuned = {
      enable = true;
      ppdSupport = true;
    };
  };
}
