{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  keyPath = "/var/lib/sops/keys.txt";
in
{
  imports = [ inputs.sops-nix.nixosModules.sops ];

  sops = {
    defaultSopsFile = lib.mkDefault ./secrets.yaml;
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

    secrets = { };
  };

  environment.systemPackages = with pkgs; [
    sops
    age
  ];
}
