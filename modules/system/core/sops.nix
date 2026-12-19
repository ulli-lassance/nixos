{
  flake.modules.nixos.system-sops =
    {
      pkgs,
      inputs,
      ...
    }:
    let
      keyPath = "/var/lib/sops/keys.txt";
      root = inputs.self.outPath;
      moduleFiles = {
        core = root + "/secrets/core.yaml";
        wireguard = root + "/secrets/wireguard.yaml";
        containers = root + "/secrets/containers.yaml";
      };
      legacyFiles = {
        core = root + "/system/core/sops/secrets.yaml";
        wireguard = root + "/modules/hosts/server/secrets.yaml";
        containers = root + "/modules/hosts/server/secrets.yaml";
      };
    in
    {
      key = "system/sops";
      imports = [ inputs.sops-nix.nixosModules.sops ];

      # Keep existing checkouts usable until the encrypted split is published.
      _module.args.secretFiles = builtins.mapAttrs (
        name: file: if builtins.pathExists file then file else legacyFiles.${name}
      ) moduleFiles;

      sops = {
        defaultSopsFormat = "yaml";

        age = {
          keyFile = null;
          generateKey = false;
          sshKeyPaths = [ ];
          sshKeyFile = "/etc/ssh/ssh_host_ed25519_key";
        };

        gnupg.sshKeyPaths = [ ];

        # Optional bootstrap key; once authorized, the SSH host key works without it.
        environment.SOPS_AGE_KEY_FILE = keyPath;
      };

      environment.systemPackages = with pkgs; [
        sops
        age
      ];
    };
}
