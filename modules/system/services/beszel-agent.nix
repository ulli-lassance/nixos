{
  flake.modules.nixos.beszel-agent =
    { config, lib, ... }:
    let
      podman = config.virtualisation.podman;
      # NixOS grants the agent access to the Podman group when both are enabled.
      monitorPodman = podman.enable && podman.dockerSocket.enable;
    in
    {
      services.beszel.agent = {
        enable = true;
        openFirewall = lib.mkDefault true;
        smartmon.enable = lib.mkDefault true;

        environment = {
          # Every agent connecting to this hub uses the same public key.
          KEY = lib.mkDefault "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAkXUOUDaoRTfJGIGjazg6ZB8ZJWXloNbn9YBD26KJxQ";
          GPU_COLLECTOR = lib.mkDefault [ "nvtop" ];
          DOCKER_HOST = lib.mkIf monitorPodman (lib.mkDefault "unix:///run/podman/podman.sock");
        };
      };

      systemd.services.beszel-agent = lib.mkIf monitorPodman {
        wants = [ "podman.socket" ];
        after = [ "podman.socket" ];
      };
    };
}
