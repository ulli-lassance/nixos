{
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../../system
    ./home-manager.nix
    ./modules
    ./settings.nix
  ];

  sops.defaultSopsFile = ./secrets.yaml;

  settings = {
    user = {
      username = "lassance";
      email = "john.lassance@gmail.com";
    };

    server = {
      domain = "lassance.net.br";
      lanIP = "192.168.15.3";
      externalInterface = "enp1s0";
    };

    network.hostName = "server";

    podman.enable = true;
    ssh.enable = true;
    avahi.enable = true;
  };

  services.containerVolumeBackup = {
    enable = true;
    destination = "${config.settings.user.home}/ssd2/backup/containerVolumes";
  };

  boot = {
    kernelPackages = pkgs.linuxPackages;
  };

  system.stateVersion = config.settings.stateVersion;
}
