{
  flake.modules.nixos.vm-hardware =
    {
      lib,
      pkgs,
      modulesPath,
      ...
    }:
    {
      imports = [
        (modulesPath + "/profiles/qemu-guest.nix")
      ];

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

      boot.kernelPackages = pkgs.linuxPackages;

      # 3D acceleration inside the vm
      hardware.graphics.enable = true;
    };
}