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
    };

    virtualisation.oci-containers.backend = "podman";

    # Keep rootless Podman services available without an active login session.
    users.users.${config.settings.user.username}.linger = true;
    systemd.services.linger-users.serviceConfig.RemainAfterExit = true;

    # for podman socket
    systemd.user.sockets.podman.wantedBy = [ "sockets.target" ];
  };
}
