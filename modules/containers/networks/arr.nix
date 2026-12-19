{
  flake.modules.nixos.containers =
    {
      pkgs,
      ...
    }:
    {
      systemd.services."podman-network-arr-net" = {
        path = [ pkgs.podman ];

        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          podman network exists arr-net || podman network create arr-net
        '';
        wantedBy = [ "multi-user.target" ];
      };
    };
}
