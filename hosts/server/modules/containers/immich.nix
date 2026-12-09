{ config, pkgs, ... }:
let
  immichPort = 2283;
  dbUser = "immich";
  dbName = "immich";
  userId = toString config.users.users.${config.settings.user.username}.uid;
  groupId = toString config.ids.gids.users;
in
{
  sops.secrets."immich/db_password" = { };

  sops.templates."immich-db.env" = {
    owner = config.settings.user.username;
    content = ''
      POSTGRES_PASSWORD=${config.sops.placeholder."immich/db_password"}
    '';
  };

  sops.templates."immich-server.env" = {
    owner = config.settings.user.username;
    content = ''
      DB_PASSWORD=${config.sops.placeholder."immich/db_password"}
    '';
  };

  systemd.tmpfiles.rules = [
    "d ${config.settings.server.volumeDirectory}/immich 0755 ${config.settings.user.username} users -"
    # The database entrypoints manage these directories. Do not reset their
    # permissions or ownership on subsequent boots or system switches.
    "d ${config.settings.server.volumeDirectory}/immich/postgres - - - -"
    "d ${config.settings.server.volumeDirectory}/immich/valkey - - - -"

    "d ${config.settings.server.containerCache}/immich 0755 ${config.settings.user.username} users -"
    "d ${config.settings.server.containerCache}/immich/machine-learning 0755 ${config.settings.user.username} users -"

    "d ${config.settings.user.home}/hd1/immich 0755 ${config.settings.user.username} users -"
  ];

  systemd.services."podman-network-immich-net" = {
    path = [ pkgs.podman ];

    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      podman network exists immich-net || podman network create immich-net
    '';
    wantedBy = [ "multi-user.target" ];
  };

  virtualisation.oci-containers.containers = {
    immich-postgres = {
      autoStart = true;
      image = "ghcr.io/immich-app/postgres:14-vectorchord0.4.3-pgvectors0.2.0@sha256:bcf63357191b76a916ae5eb93464d65c07511da41e3bf7a8416db519b40b1c23";

      environmentFiles = [ config.sops.templates."immich-db.env".path ];

      environment = {
        POSTGRES_USER = dbUser;
        POSTGRES_DB = dbName;
        POSTGRES_INITDB_ARGS = "--data-checksums";
      };

      volumes = [
        "${config.settings.server.volumeDirectory}/immich/postgres:/var/lib/postgresql/data"
      ];

      extraOptions = [
        "--network=immich-net"
        "--shm-size=128mb"
      ];
    };

    immich-valkey = {
      autoStart = true;
      image = "docker.io/valkey/valkey:9@sha256:4963247afc4cd33c7d3b2d2816b9f7f8eeebab148d29056c2ca4d7cbc966f2d9";

      volumes = [
        "${config.settings.server.volumeDirectory}/immich/valkey:/data"
      ];

      extraOptions = [
        "--network=immich-net"
      ];
    };

    immich-machine-learning = {
      autoStart = true;
      labels = {
        "io.containers.autoupdate" = "registry";
      };

      image = "ghcr.io/immich-app/immich-machine-learning:release-openvino";

      volumes = [
        "${config.settings.server.containerCache}/immich/machine-learning:/cache"
      ];

      extraOptions = [
        "--network=immich-net"
        "--device=/dev/dri:/dev/dri"
        "--group-add=${toString config.ids.gids.render}"
      ];
    };

    immich-server = {
      autoStart = true;
      dependsOn = [
        "immich-postgres"
        "immich-valkey"
        "immich-machine-learning"
      ];
      labels = {
        "io.containers.autoupdate" = "registry";
      };

      image = "ghcr.io/immich-app/immich-server:release";

      # Keep uploads and generated files owned by the host user instead of
      # root; the image has no PUID/PGID support.
      user = "${userId}:${groupId}";

      environmentFiles = [ config.sops.templates."immich-server.env".path ];

      environment = {
        DB_HOSTNAME = "immich-postgres";
        DB_USERNAME = dbUser;
        DB_DATABASE_NAME = dbName;
        REDIS_HOSTNAME = "immich-valkey";
        IMMICH_MACHINE_LEARNING_URL = "http://immich-machine-learning:3003";
      };

      volumes = [
        "${config.settings.user.home}/hd1/immich:/data"
        "${config.settings.user.home}/ssd2/pictures:/external_photos"
        "/etc/localtime:/etc/localtime:ro"
      ];

      ports = [ "127.0.0.1:${toString immichPort}:${toString immichPort}" ];

      extraOptions = [
        "--network=immich-net"
        "--device=/dev/dri:/dev/dri"
        "--group-add=${toString config.ids.gids.render}"
      ];
    };
  };

  systemd.services."podman-immich-postgres" = {
    after = [ "podman-network-immich-net.service" ];
    requires = [ "podman-network-immich-net.service" ];
  };

  systemd.services."podman-immich-valkey" = {
    after = [ "podman-network-immich-net.service" ];
    requires = [ "podman-network-immich-net.service" ];
  };

  systemd.services."podman-immich-machine-learning" = {
    after = [ "podman-network-immich-net.service" ];
    requires = [ "podman-network-immich-net.service" ];
  };

  systemd.services."podman-immich-server" = {
    after = [ "podman-network-immich-net.service" ];
    requires = [ "podman-network-immich-net.service" ];
  };

  services.nginx.virtualHosts."immich.lan.${config.settings.server.domain}" = {
    serverAliases = [ "immich.${config.settings.server.domain}" ];

    useACMEHost = config.settings.server.domain;
    forceSSL = true;

    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString immichPort}";
      proxyWebsockets = true;
      extraConfig = ''
        proxy_buffering off;
        proxy_request_buffering off;

        client_max_body_size 50000M;
        client_body_buffer_size 1024k;

        proxy_read_timeout 600s;
        proxy_send_timeout 600s;
        proxy_connect_timeout 600s;
      '';
    };
  };
}
