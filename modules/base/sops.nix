{
  flake.modules.nixos.base-sops =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      key = "base/sops";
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

      environment.systemPackages = with pkgs; [
        sops
        age
      ];
    };
}
