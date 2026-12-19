{
  flake.modules.nixos.desktop-hardware =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.enableRedistributableFirmware = lib.mkDefault true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

      boot = {
        kernelPackages = pkgs.linuxPackages_latest;
        kernelModules = [
          "kvm-intel"
          "ntsync"
        ];
        initrd.availableKernelModules = [
          "xhci_pci"
          "ahci"
          "nvme"
          "usb_storage"
          "usbhid"
          "sd_mod"
        ];
      };

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-uuid/380fed48-1e1e-410d-8b98-5e85ec44d82a";
          fsType = "ext4";
        };

        "/boot" = {
          device = "/dev/disk/by-uuid/AF15-37ED";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };

        "/mnt/ssd1" = {
          device = "/dev/disk/by-uuid/78d3ff13-76f2-4c14-af3f-e22b30d0eabb";
          fsType = "ext4";
          options = [ "nofail" ];
        };

        "/mnt/hd1" = {
          device = "/dev/disk/by-uuid/aae85298-ced9-4e03-9910-7e550d30f36a";
          fsType = "ext4";
          options = [ "nofail" ];
        };
      };
    };
}
