{ config, lib, ... }:
let
  username = config.settings.user.username;
  user = config.users.users.${username};
  userUnit = "user@${toString user.uid}.service";
in
{
  virtualisation.podman.autoPrune = {
    enable = true;
    dates = "weekly";
    # NixOS already supplies --force.
    flags = [ ];
  };

  # Prune the server's rootless storage, not root's. The command does not need
  # the rootful API service, but it does need this user's runtime directory.
  systemd.services.podman-prune = {
    after = lib.mkForce [ userUnit ];
    requires = lib.mkForce [ userUnit ];
    serviceConfig.User = username;
    environment = {
      HOME = user.home;
      XDG_RUNTIME_DIR = "/run/user/${toString user.uid}";
    };
  };
}
