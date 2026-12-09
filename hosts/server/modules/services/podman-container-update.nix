{
  ...
}:
{
  # The timer ships with Podman but is not enabled by the NixOS module.
  systemd.timers.podman-auto-update.wantedBy = [ "timers.target" ];
}
