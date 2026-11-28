{ ... }: {
  imports = [
    ./settings.nix
    ./boot.nix
    ./locale.nix
    ./zram.nix
    ./network.nix
    ./nix.nix
    ./packages.nix
    ./shell.nix
    ./sops
    ./users.nix
    ./storage-optimization.nix
    ./polkit.nix
    ./journald.nix
  ];
}
