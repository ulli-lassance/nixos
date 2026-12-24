#!/usr/bin/env bash
set -euo pipefail

fail() {
  printf '%s\n' "$*" >&2
  exit 1
}

case "${1:-}" in
  migrate)
    old_name=@persistant
    new_name=@persist
    ;;
  rollback)
    old_name=@persist
    new_name=@persistant
    ;;
  *) fail "Usage: sudo bash $0 {migrate|rollback} /dev/disk/by-uuid/<Btrfs-UUID>" ;;
esac

[[ $# == 2 ]] || fail "Specify exactly one Btrfs partition."
[[ $EUID == 0 ]] || fail "Run this script as root from the live USB."
[[ -b $2 ]] || fail "Not a block device: $2"
device=$(readlink -e -- "$2")
[[ $(blkid -p -s TYPE -o value -- "$device") == btrfs ]] ||
  fail "Not a Btrfs device: $device"
if findmnt --source "$device" --first-only --noheadings >/dev/null; then
  fail "$device is mounted. Unmount its filesystems in the live USB first."
fi

top_level=$(mktemp -d)
trap 'rmdir -- "$top_level"' EXIT
mount -t btrfs -o subvolid=5 -- "$device" "$top_level"
trap 'umount -- "$top_level" && rmdir -- "$top_level"' EXIT

source_path=$top_level/$old_name
destination_path=$top_level/$new_name
btrfs subvolume show "$source_path" >/dev/null ||
  fail "Expected Btrfs subvolume $old_name on $device."
[[ ! -e $destination_path && ! -L $destination_path ]] ||
  fail "$new_name already exists on $device."

mv --no-clobber --no-target-directory -- "$source_path" "$destination_path"
[[ ! -e $source_path ]] || fail "$old_name was not renamed."
btrfs subvolume show "$destination_path" >/dev/null
umount -- "$top_level"
trap 'rmdir -- "$top_level"' EXIT
printf 'Renamed %s to %s on %s.\n' "$old_name" "$new_name" "$device"
