{
  flake.modules.nixos.ssh = { lib, ... }: {
    services.openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        UsePAM = true;
        PasswordAuthentication = lib.mkDefault true;
        PermitRootLogin = "no";
      };
    };
  };
}
