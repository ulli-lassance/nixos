# Install the preservation VM

1. Boot the NixOS ISO in UEFI mode. Open Bash in the flake root (the directory
   containing `flake.nix`). Use `lsblk` to confirm `/dev/vda` is the VM disk
   you intend to erase.

2. Format the disk and mount it at `/mnt`:

   ```bash
   disko=$(nix --extra-experimental-features 'nix-command flakes' \
     build --no-link --print-out-paths \
     "path:$PWD#nixosConfigurations.vm.config.system.build.destroyFormatMount") &&
     sudo "$disko/bin/disko-destroy-format-mount"
   ```

3. Set `key` to the pre-generated **private SSH host key** matching the VM's
   SOPS recipient. Its public key must be beside it with a `.pub` suffix.

   ```bash
   key=/path/to/vm/ssh_host_ed25519_key
   dest=/mnt/persistant/etc/ssh/ssh_host_ed25519_key
   sudo install -D -m 0600 "$key" "$dest" &&
     sudo install -D -m 0644 "$key.pub" "$dest.pub"
   ```

4. Bind-mount the SSH directory so SOPS can read the host key during installer
   activation. Normal boots set up this mount in the initrd. Then install and
   reboot from the VM disk:

   ```bash
   sudo mount --mkdir --bind /mnt/persistant/etc/ssh /mnt/etc/ssh &&
     sudo nixos-install --no-root-passwd --flake "path:$PWD#vm"
   ```
