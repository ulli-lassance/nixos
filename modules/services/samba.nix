{ config, ... }:
let
  inherit (config.flake.modules.nixos) base-sops;
in
{
  flake.modules.nixos.samba =
    {
      config,
      lib,
      secretFiles,
      ...
    }:
    let
      inherit (config.settings.user) username;
      managePassword = builtins.pathExists secretFiles.samba;
    in
    {
      imports = [ base-sops ];

      # Leave existing Samba accounts in place until the encrypted password is added.
      sops.secrets.samba_password = lib.mkIf managePassword {
        sopsFile = secretFiles.samba;
        restartUnits = [ "samba-password.service" ];
      };

      systemd.services.samba-password = lib.mkIf managePassword {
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
        openFirewall = true;
        settings = {
          global = {
            workgroup = "WORKGROUP";
            "server string" = "n150";
            "netbios name" = "n150";
            "security" = "user";
            "guest account" = "nobody";
            "map to guest" = "bad user";

            "map archive" = "no";
            "map hidden" = "no";
            "map system" = "no";
            "store dos attributes" = "yes";
          };
          storage = {
            path = "${config.settings.user.home}";
            browseable = "yes";
            "writeable" = "yes";
            "guest ok" = "no";
            "force user" = username;
            "create mask" = "0644";
            "directory mask" = "0755";
          };
        };
      };

      # for windows discovery
      services.samba-wsdd = {
        openFirewall = true;
        enable = true;
      };
    };
}
