# Rename the desktop persistence subvolume

This migrates the existing desktop from `/persistant` (`@persistant`) to
`/persist` (`@persist`). The Btrfs subvolume is renamed in place. Do not run
Disko or the fresh-install commands for this migration.

## 1. Prepare the new generation on the installed desktop

Back up the contents of `/persistant` to separate storage and verify the backup,
including the SSH host key in `/persistant/etc/ssh` used by SOPS. Preserve
ownership, permissions and symlinks.

Record the Btrfs **filesystem UUID** and note the current boot generation:

```bash
sudo findmnt --mountpoint /persistant -o SOURCE,FSTYPE,FSROOT,UUID
sudo nixos-rebuild list-generations
```

Check that `FSTYPE` is `btrfs` and `FSROOT` is `/@persistant`. Put
[`migrate-persist.sh`](migrate-persist.sh) somewhere accessible from the live USB
(for example, on a separate USB drive).

From the root of this repo on the installed desktop, prepare the updated boot
entry:

```bash
sudo nixos-rebuild boot --flake "path:$PWD#desktop"
```

Use `boot` so the running system keeps its existing mounts. If the rebuild
fails, stop here. Once it succeeds, boot directly into the live USB using the
firmware boot menu; the new desktop generation needs the rename before it can
boot.

## 2. Rename the subvolume from the live USB

In the live USB terminal:

```bash
lsblk -o NAME,PATH,FSTYPE,UUID,MOUNTPOINTS
```

Match the UUID you recorded. Leave the installed Btrfs partition unmounted
(unmount any of its mounts if the live environment mounted them). Replace both
placeholders below:

```bash
device=/dev/disk/by-uuid/REPLACE_WITH_BTRFS_UUID
script=/path/to/migrate-persist.sh
sudo bash "$script" migrate "$device"
```

The script temporarily mounts Btrfs subvolume ID 5, checks that `@persistant`
exists and `@persist` is unused, renames the subvolume, and unmounts it. If the
script reports an error, check the subvolume names before proceeding.

## 3. Verify after boot

Reboot from the internal disk into the new generation. Check the mount and
the early-boot SSH bind mount:

```bash
findmnt --mountpoint /persist -o TARGET,FSTYPE,FSROOT
findmnt --mountpoint /etc/ssh -o TARGET,FSTYPE,FSROOT
sudo test -s /persist/etc/ssh/ssh_host_ed25519_key && echo 'Host key present'
```

Expect `FSROOT` to be `/@persist` for `/persist` and `/@persist/etc/ssh` for
`/etc/ssh`.

## Roll back if needed

Older systemd-boot entries still expect `@persistant`. To boot one after the
rename, return to the live USB, set `device` and `script` as above, and reverse
the rename:

```bash
sudo bash "$script" rollback "$device"
```

Then select the previous generation in the systemd-boot menu.
