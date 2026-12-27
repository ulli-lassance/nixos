{
  flake.modules.nixos.keyring = {
    services.oo7.enable = true;

    security.pam.services.greetd.oo7.enable = true;
  };
}
