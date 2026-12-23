{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.nixosConfigurations.vm = inputs.nixpkgs.lib.nixosSystem {
    specialArgs = { inherit inputs; };
    modules = [ nixos.vm ];
  };

  flake.modules.nixos.vm = { config, ... }: {
    imports = with nixos; [
      base
      vm-features
      ./_hardware.nix
      ./_disko.nix
    ];

    settings.user.username = "ulli";

    # vm password: vm
    users.users = {
      ${config.settings.user.username}.hashedPassword =
        "$6$rEEtiZsgEvD7bpq7$V.2fD6JHKEbdsZJ4SJPnMnzHR///Ex9/lnzWyqt7Ie52GjyPGsLX51evvCJWWMzOP3.te33exRoYMFGgdBtGl1";
      root.hashedPassword = "$6$rEEtiZsgEvD7bpq7$V.2fD6JHKEbdsZJ4SJPnMnzHR///Ex9/lnzWyqt7Ie52GjyPGsLX51evvCJWWMzOP3.te33exRoYMFGgdBtGl1";
    };

    # following configuration is used only when building VMs with build-vm
    virtualisation.vmVariant.virtualisation = {
      cores = 4;
      memorySize = 1024 * 6; # MiB
      graphics = true;

      # forward ssh port to 2222
      forwardPorts = [
        {
          from = "host";
          proto = "tcp";
          host.address = "127.0.0.1";
          host.port = 2222;
          guest.port = 22;
        }
      ];

      # virtual gpu
      qemu.options = [
        "-vga none"
        "-device virtio-vga-gl"
        "-display gtk,gl=on"
      ];
    };

    networking.hostName = "vm";
    system.stateVersion = "26.11";
  };
}
