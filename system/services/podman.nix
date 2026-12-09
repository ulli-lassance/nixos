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

    # Keep the socket's group id stable so containers that drop privileges
    # (homepage) can request access with a numeric PGID.
    users.groups.podman.gid = 1500;

    virtualisation.oci-containers.backend = "podman";
  };
}
