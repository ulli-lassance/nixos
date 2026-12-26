{
  flake.modules.nixos.containers =
    {
      config,
      lib,
      pkgs,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.containers)
        cacheDirectory
        immich
        ingress
        renderDevice
        volumeDirectory
        ;
      inherit (config.settings.user) username;
      stateDir = "${volumeDirectory}/immich";
      cacheDir = "${cacheDirectory}/immich";
      immichVersion = "v4";
      port = "2283";
      dbUser = "immich";
      dbName = "immich";
      userId = toString config.users.users.${username}.uid;
      groupId = toString config.ids.gids.users;
      networkUnit = [ "podman-network-immich-net.service" ];
      renderOptions = lib.optionals (renderDevice != null) [
        "--device=${renderDevice}:/dev/dri"
        "--group-add=${toString config.ids.gids.render}"
      ];
    in
    {
      options.settings.containers.immich = {
        uploadDirectory = lib.mkOption {
          type = lib.types.path;
          default = "${stateDir}/library";
          description = "Host directory for uploads and generated files.";
        };

        externalPhotos = lib.mkOption {
          type = lib.types.nullOr lib.types.path;
          default = null;
          description = "Optional host directory to mount as an external photo library.";
        };
      };

      config = {
        sops.secrets."immich/db_password".sopsFile = secretFiles.containers;

        sops.templates."immich-db.env" = {
          owner = username;
          content = ''
            POSTGRES_PASSWORD=${config.sops.placeholder."immich/db_password"}
          '';
        };

        sops.templates."immich-server.env" = {
          owner = username;
          content = ''
            DB_PASSWORD=${config.sops.placeholder."immich/db_password"}
          '';
        };

        systemd.tmpfiles.rules = [
          "d ${stateDir} 0755 ${username} users -"
          # The database entrypoints manage these directories. Do not reset their
          # permissions or ownership on subsequent boots or system switches.
          "d ${stateDir}/postgres - - - -"
          "d ${stateDir}/valkey - - - -"

          "d ${cacheDir} 0755 ${username} users -"
          "d ${cacheDir}/machine-learning 0755 ${username} users -"
          "d ${cacheDir}/server 0755 ${username} users -"

          "d ${immich.uploadDirectory} 0755 ${username} users -"
        ];

        systemd.services = {
          podman-network-immich-net = {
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
        }
        //
          lib.genAttrs
            [
              "podman-immich-postgres"
              "podman-immich-valkey"
              "podman-immich-machine-learning"
              "podman-immich-server"
            ]
            (_: {
              after = networkUnit;
              requires = networkUnit;
            });

        virtualisation.oci-containers.containers = {
          immich-postgres = {
            autoStart = true;
            # Remove the -upgrade suffix after verifying the PostgreSQL 14 -> 19 migration.
            image = "ghcr.io/immich-app/postgres:19-vectorchord1.5.0-upgrade";

            environmentFiles = [ config.sops.templates."immich-db.env".path ];

            environment = {
              POSTGRES_USER = dbUser;
              POSTGRES_DB = dbName;
              POSTGRES_INITDB_ARGS = "--data-checksums";
            };

            volumes = [
              "${stateDir}/postgres:/var/lib/postgresql"
            ];

            networks = [ "immich-net" ];
            extraOptions = [ "--shm-size=128mb" ];
          };

          immich-valkey = {
            autoStart = true;
            image = "docker.io/valkey/valkey:9@sha256:4963247afc4cd33c7d3b2d2816b9f7f8eeebab148d29056c2ca4d7cbc966f2d9";

            volumes = [
              "${stateDir}/valkey:/data"
            ];

            networks = [ "immich-net" ];
          };

          immich-machine-learning = {
            autoStart = true;
            labels = {
              "io.containers.autoupdate" = "registry";
            };

            image = "ghcr.io/immich-app/immich-machine-learning:${immichVersion}${
              lib.optionalString (renderDevice != null) "-openvino"
            }";

            volumes = [
              "${cacheDir}/machine-learning:/cache"
            ];

            networks = [ "immich-net" ];
            extraOptions = renderOptions;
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

            image = "ghcr.io/immich-app/immich-server:${immichVersion}";

            # Keep uploads and generated files owned by the host user instead of
            # root; the image has no PUID/PGID support.
            user = "${userId}:${groupId}";

            environmentFiles = [ config.sops.templates."immich-server.env".path ];

            environment = {
              DB_HOSTNAME = "immich-postgres";
              DB_USERNAME = dbUser;
              DB_DATABASE_NAME = dbName;
              REDIS_HOSTNAME = "immich-valkey";
              IMMICH_CONFIG_MACHINE_LEARNING_URLS = "http://immich-machine-learning:3003";
            };

            volumes = [
              "${immich.uploadDirectory}:/data"
              "${cacheDir}/server:/cache"
            ]
            ++ lib.optional (immich.externalPhotos != null) "${immich.externalPhotos}:/external_photos"
            ++ [
              "/etc/localtime:/etc/localtime:ro"
            ];

            ports = [ "127.0.0.1:${port}:${port}" ];

            networks = [ "immich-net" ];
            extraOptions = renderOptions;
          };
        };

        services.nginx.virtualHosts."immich.lan.${ingress.domain}" = {
          serverAliases = [ "immich.${ingress.domain}" ];

          useACMEHost = ingress.domain;
          forceSSL = true;

          locations."/" = {
            proxyPass = "http://127.0.0.1:${port}";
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
      };
    };
}
