{ config, ... }:
{
  flake.modules.nixos.libvirt =
    { config, pkgs, ... }:
    {
      key = "system/services/libvirt";

      virtualisation.libvirtd = {
        enable = true;
        onBoot = "ignore";
        onShutdown = "shutdown";
        qemu = {
          package = pkgs.qemu_kvm;
          swtpm.enable = true;
          vhostUserPackages = with pkgs; [ virtiofsd ];
          # Run QEMU as the primary user.
          verbatimConfig = ''
            user = "${config.settings.user.username}"
            group = "libvirtd"
            namespaces = []
          '';
        };
      };

      networking.firewall.trustedInterfaces = [ "virbr0" ];
      users.users.${config.settings.user.username}.extraGroups = [ "libvirtd" ];
    };

  flake.modules.nixos.virt-manager = {
    imports = [ config.flake.modules.nixos.libvirt ];
    programs.virt-manager.enable = true;
    virtualisation.spiceUSBRedirection.enable = true;
  };
}
