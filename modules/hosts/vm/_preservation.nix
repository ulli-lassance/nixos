{
  config,
  inputs,
  lib,
  pkgs,
  utils,
  ...
}:
let
  rootDevice = config.fileSystems."/".device;
  rootDeviceUnit = "${utils.escapeSystemdPath rootDevice}.device";
in
{
  imports = [ inputs.preservation.nixosModules.preservation ];

  # Capture the empty root during provisioning, before the installer writes to it.
  disko.devices.disk.main.content.partitions.root.content.postCreateHook = ''
    top_level=$(mktemp -d)
    mount -t btrfs -o subvolid=5 "$device" "$top_level"
    trap 'umount "$top_level" && rmdir "$top_level"' EXIT
    if [ ! -e "$top_level/@root-blank" ]; then
      # Disko disables globbing in the creation script.
      set +f
      shopt -s dotglob nullglob
      entries=("$top_level/@root/"*)
      if (( ''${#entries[@]} != 0 )); then
        echo "Refusing to snapshot a nonempty @root as @root-blank" >&2
        exit 1
      fi
      btrfs subvolume snapshot -r "$top_level/@root" "$top_level/@root-blank"
    fi
  '';

  boot.initrd.systemd.services.reset-root = {
    description = "Reset the Btrfs root to its blank snapshot";
    requiredBy = [ "sysroot.mount" ];
    before = [
      "sysroot.mount"
      "shutdown.target"
    ];
    conflicts = [ "shutdown.target" ];
    requires = [ rootDeviceUnit ];
    after = [ rootDeviceUnit ];
    unitConfig = {
      DefaultDependencies = false;
      ConditionPathIsMountPoint = "!/sysroot";
    };
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    path = with pkgs; [
      btrfs-progs
      coreutils
      util-linux
    ];
    script = ''
      top_level=$(mktemp -d /run/root-reset.XXXXXX)
      mount -t btrfs -o subvolid=5 ${lib.escapeShellArg rootDevice} "$top_level"
      trap 'umount "$top_level" && rmdir "$top_level"' EXIT

      if [[ $(btrfs property get -ts "$top_level/@root-blank" ro) != ro=true ]]; then
        echo "Missing or writable @root-blank; refusing to reset @root" >&2
        exit 1
      fi

      if [[ -e "$top_level/@root-next" ]]; then
        btrfs subvolume delete "$top_level/@root-next"
      fi
      btrfs subvolume snapshot "$top_level/@root-blank" "$top_level/@root-next"
      if [[ -e "$top_level/@root" ]]; then
        btrfs subvolume delete --recursive "$top_level/@root"
      fi
      mv -T "$top_level/@root-next" "$top_level/@root"
    '';
  };

  preservation = {
    enable = true;
    preserveAt."/persistant" = {
      directories = [
        {
          # SOPS needs the SSH host key during activation, before user creation.
          directory = "/etc/ssh";
          inInitrd = true;
        }
        {
          directory = "/var/lib/nixos";
          inInitrd = true;
        }
        # Keep last-run timestamps for all system timers with Persistent=true.
        "/var/lib/systemd/timers"
      ];
      files = [
        {
          file = "/etc/machine-id";
          inInitrd = true;
        }
        {
          file = "/var/lib/systemd/random-seed";
          mode = "0600";
          inInitrd = true;
        }
      ];
    };
  };

  systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
}
