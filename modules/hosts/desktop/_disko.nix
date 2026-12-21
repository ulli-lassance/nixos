{ inputs, ... }:
let
  btrfsMount = mountpoint: {
    inherit mountpoint;
    mountOptions = [
      "compress=zstd"
      "noatime"
    ];
  };
in
{
  imports = [ inputs.disko.nixosModules.disko ];

  disko.devices.disk.main = {
    device = "/dev/nvme0n1";
    type = "disk";
    content = {
      type = "gpt";
      partitions = {
        ESP = {
          type = "EF00";
          size = "1G";
          content = {
            type = "filesystem";
            format = "vfat";
            mountpoint = "/boot";
            mountOptions = [ "umask=0077" ];
          };
        };
        root = {
          size = "100%";
          content = {
            type = "btrfs";
            subvolumes = {
              "@root" = btrfsMount "/";
              "@home" = btrfsMount "/home";
              "@nix" = btrfsMount "/nix";
              "@log" = btrfsMount "/var/log";
              "@persistant" = btrfsMount "/persistant";
            };
          };
        };
      };
    };
  };

  fileSystems = {
    "/home".neededForBoot = true;
    "/nix".neededForBoot = true;
    "/persistant".neededForBoot = true;
    "/var/log".neededForBoot = true;
  };
}
