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
      autoPrune = {
        enable = true;
        flags = [ "--all" ];
        dates = "weekly";
      };

      dockerSocket.enable = true;
    };

    users.groups.podman.gid = 990;

    virtualisation.oci-containers.backend = "podman";
  };
}
