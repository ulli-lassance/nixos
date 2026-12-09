{
  config,
  lib,
  ...
}:
let
  cfg = config.settings.podman;
in
{
  options.settings.podman = {
    enable = lib.mkEnableOption "enables podman and sets it as the oci-container backend";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.podman = {
      enable = true;
      dockerCompat = true;
      autoPrune.enable = true;

      # Expose the rootful socket for container integrations (homepage and
      # beszel-agent) and let NixOS grant podman-group access to services
      # that request it.
      dockerSocket.enable = true;
    };

    users.groups.podman.gid = 990;

    virtualisation.oci-containers.backend = "podman";
  };
}
