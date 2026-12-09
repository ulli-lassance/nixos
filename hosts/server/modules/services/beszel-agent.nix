{
  pkgs,
  ...
}:

{
  services.beszel.agent = {
    enable = true;
    openFirewall = true;

    smartmon.enable = true;
    environment = {
      DOCKER_HOST = "unix:///run/podman/podman.sock";
      KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAkXUOUDaoRTfJGIGjazg6ZB8ZJWXloNbn9YBD26KJxQ";
      GPU_COLLECTOR = "nvtop";
    };

    extraPath = [ pkgs.nvtopPackages.intel ];
  };

  systemd.services.beszel-agent = {
    wants = [ "podman.socket" ];
    after = [ "podman.socket" ];
  };
}
