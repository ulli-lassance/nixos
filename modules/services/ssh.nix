{
  flake.modules.nixos.ssh = {
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        UsePAM = true;
        PasswordAuthentication = true;
        PermitRootLogin = "no";
      };
    };
  };
}
