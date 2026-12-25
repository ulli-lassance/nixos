{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  # so you dont build the cachyos kernel
  imports = [ inputs.chaotic.nixosModules.nyx-cache ];

  services.udev.extraHwdb = ''
    evdev:input:b0003v*p*e*-e0,1,4,*
     KEYBOARD_KEY_70039=esc
  '';

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # needed for Steam/Wine
  };

  powerManagement.cpuFreqGovernor = lib.mkDefault "performance";

  boot = {
    # kernelPackages = pkgs.linuxPackages_latest;
    kernelPackages = inputs.chaotic.legacyPackages.x86_64-linux.linuxPackages_cachyos;

    kernel.sysctl = {
      "kernel.sched_autogroup_enabled" = 1;
      "vm.max_map_count" = 2147483642;
    };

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
