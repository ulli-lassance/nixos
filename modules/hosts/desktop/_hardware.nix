{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
{
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # needed for Steam/Wine
  };

  boot = {
    kernelPackages =
      inputs.chaotic.legacyPackages.${pkgs.stdenv.hostPlatform.system}.linuxPackages_cachyos;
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
    "/mnt/ssd1" = {
      device = "/dev/disk/by-uuid/78d3ff13-76f2-4c14-af3f-e22b30d0eabb";
      fsType = "ext4";
      options = [ "nofail" ];
    };

    "/mnt/hd2" = {
      device = "/dev/disk/by-uuid/1d691822-1552-46ac-9a3f-c8f1688dd8e8";
      fsType = "ext4";
      options = [ "nofail" ];
    };
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
