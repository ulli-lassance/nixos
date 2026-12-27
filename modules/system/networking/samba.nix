{ config, ... }:
let
  inherit (config.flake.modules.nixos) sops;
in
{
  flake.modules.nixos.samba =
    {
      config,
      lib,
      options,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.user) username;
    in
    {
      imports = [ sops ];

      config = {
        sops.secrets.samba_password = {
          sopsFile = secretFiles.samba;
          restartUnits = [ "samba-password.service" ];
        };

        systemd.services.samba-password = {
          description = "Set the Samba password from SOPS";
          wantedBy = [ "multi-user.target" ];
          requiredBy = [ "samba-smbd.service" ];
          before = [ "samba-smbd.service" ];
          after = [ "sops-install-secrets.service" ];
          unitConfig.RequiresMountsFor = "/var/lib/samba";
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            LoadCredential = "samba-password:${config.sops.secrets.samba_password.path}";
          };
          script = ''
            set -euo pipefail
            password=$(<"$CREDENTIALS_DIRECTORY/samba-password")
            if [[ -z "$password" || "$password" == *$'\n'* || "$password" == *$'\r'* ]]; then
              echo "The Samba password must be a single, non-empty line." >&2
              exit 1
            fi
            printf '%s\n%s\n' "$password" "$password" |
              ${lib.getBin config.services.samba.package}/bin/smbpasswd -c /etc/samba/smb.conf -s -a -- ${lib.escapeShellArg username}
          '';
        };

        services.samba = {
          enable = true;
          nmbd.enable = false;
          winbindd.enable = false;

          settings.global."smb ports" = "445";
          settings.storage = {
            path = config.settings.user.home;
            browseable = "yes";
            "read only" = "no";
            "guest ok" = "no";
            "valid users" = [ username ];
          };
        };

        networking.firewall.allowedTCPPorts = lib.mkIf (
          config.services.samba.enable && config.services.samba.smbd.enable
        ) [ 445 ];

        services.avahi.extraServiceFiles.smb =
          lib.mkIf
            (config.services.avahi.enable && config.services.samba.enable && config.services.samba.smbd.enable)
            ''
              <?xml version="1.0" standalone="no"?>
              <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
              <service-group>
                <name replace-wildcards="yes">%h</name>
                <service>
                  <type>_smb._tcp</type>
                  <port>445</port>
                </service>
              </service-group>
            '';
      }
      // lib.optionalAttrs (options ? preservation) {
        preservation.preserveAt."/persist".directories = lib.mkIf (
          config.preservation.enable && config.services.samba.enable
        ) [ "/var/lib/samba" ];
      };
    };
}
