{
  flake.modules.nixos.system-sops =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      key = "system/sops";
      imports = [ inputs.sops-nix.nixosModules.sops ];

      _module.args.secretFiles = {
        core = inputs.self.outPath + "/secrets/core.yaml";
        wireguard = inputs.self.outPath + "/secrets/wireguard.yaml";
        containers = inputs.self.outPath + "/secrets/containers.yaml";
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

        # Optional age key for interactive SOPS commands.
        environment.SOPS_AGE_KEY_FILE = "/var/lib/sops/keys.txt";
      };

      environment.systemPackages = with pkgs; [
        sops
        age
      ];
    };
}
