{ config, ... }:
let
  inherit (config.flake.modules.nixos) sops;
in
{
  flake.modules.nixos.sops =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      key = "services/sops";
      imports = [ inputs.sops-nix.nixosModules.sops ];

      _module.args.secretFiles = {
        core = inputs.self.outPath + "/secrets/core.yaml";
        wireguard = inputs.self.outPath + "/secrets/wireguard.yaml";
        containers = inputs.self.outPath + "/secrets/containers.yaml";
        samba = inputs.self.outPath + "/secrets/samba.yaml";
      };

      sops = {
        defaultSopsFormat = "yaml";

        age = {
          keyFile = null;
          generateKey = false;
          sshKeyPaths = [ ];
          sshKeyFile = "/etc/ssh/ssh_host_ed25519_key";
        };

        gnupg.sshKeyPaths = [ ];
      };

      environment.systemPackages = [
        pkgs.sops
        pkgs.age
      ];
    };

  flake.modules.nixos.sops-host-credentials =
    {
      config,
      lib,
      pkgs,
      secretFiles,
      ...
    }:
    let
      tokenPath = lib.escapeShellArg config.sops.secrets.github_token.path;
      githubCredentialHelper = pkgs.writeShellScript "git-credential-github-token" ''
        if [ "$1" != get ]; then
          exit 0
        fi

        token="''${GITHUB_TOKEN:-}"
        if [ -z "$token" ] && [ -r ${tokenPath} ]; then
          token=$(< ${tokenPath})
        fi

        if [ -n "$token" ]; then
          printf '%s\n' 'username=x-access-token' "password=$token"
        fi
      '';
    in
    {
      imports = [ sops ];

      sops.secrets = {
        user_password = {
          sopsFile = secretFiles.core;
          neededForUsers = true;
        };
        root_password = {
          sopsFile = secretFiles.core;
          neededForUsers = true;
        };
        github_token = {
          sopsFile = secretFiles.core;
          owner = config.settings.user.username;
          mode = "0400";
        };
      };

      users.users = {
        "${config.settings.user.username}".hashedPasswordFile = config.sops.secrets.user_password.path;
        root.hashedPasswordFile = config.sops.secrets.root_password.path;
      };

      hj.xdg.config.files."git/config".value.credential."https://github.com".helper = [
        ""
        "${githubCredentialHelper}"
      ];

      programs.fish.interactiveShellInit = ''
        if test -r ${config.sops.secrets.github_token.path}
          set -gx GITHUB_TOKEN (cat ${config.sops.secrets.github_token.path})
        end
      '';
    };
}
