{
  flake.modules.nixos.server-hardware =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.settings.user) home;
    in
    {
      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-media-driver
          intel-compute-runtime
          vpl-gpu-rt
        ];
      };
      environment.systemPackages = with pkgs; [
        intel-gpu-tools
      ];

      boot = {
        kernelPackages = pkgs.linuxPackages;
        kernelModules = [ "kvm-intel" ];
        kernelParams = [ "i915.enable_guc=3" ];
        initrd.availableKernelModules = [
          "xhci_pci"
          "ahci"
          "nvme"
          "usbhid"
          "usb_storage"
          "sd_mod"
        ];
      };

      fileSystems = {
        "/" = {
          device = "/dev/disk/by-uuid/b9533d0a-2085-4bab-adfe-190a6fa9894e";
          fsType = "ext4";
        };

        "/boot" = {
          device = "/dev/disk/by-uuid/F3B3-98E5";
          fsType = "vfat";
          options = [
            "fmask=0077"
            "dmask=0077"
          ];
        };

        "${home}/ssd2" = {
          device = "/dev/disk/by-uuid/ad6a7e42-4ce2-47bb-a270-82d28cee2d37";
          fsType = "ext4";
          options = [ "nofail" ];
        };

        "${home}/hd1" = {
          device = "/dev/disk/by-uuid/e0a29dfc-87f7-4465-8387-62ff29655731";
          fsType = "btrfs";
          options = [
            "nofail"
            "compress=zstd:1"
            "space_cache=v2"
            "autodefrag"
            "noatime"
          ];
        };
      };

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      hardware.enableRedistributableFirmware = lib.mkDefault true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
    };
}
