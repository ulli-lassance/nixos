{
  flake.modules.nixos.podman = {
    key = "services/podman";

    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      autoPrune = {
        enable = true;
        flags = [ "--all" ];
        dates = "weekly";
      };

      dockerSocket.enable = true;
    };

    users.groups.podman.gid = 990;
    systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
  };
}
