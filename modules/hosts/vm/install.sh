#!/usr/bin/env bash

set -euo pipefail

script_path="$(readlink -f -- "$0")"

if (( EUID != 0 )); then
  exec sudo -- "$script_path" "$@"
fi

if (( $# > 1 )); then
  echo "Usage: $script_path [disk-device]" >&2
  exit 2
fi

repo_root="$(cd -- "$(dirname -- "$script_path")/../../.." && pwd)"
disk="$(readlink -f -- "${1:-/dev/vda}")"

if [[ ! -b "$disk" ]]; then
  echo "Not a block device: $disk" >&2
  exit 1
fi

echo "The following disk will be erased and used to install the VM host:"
lsblk -o NAME,SIZE,MODEL,TYPE,MOUNTPOINTS "$disk"
read -r -p "Type 'ERASE $disk' to continue: " confirmation

if [[ "$confirmation" != "ERASE $disk" ]]; then
  echo "Installation cancelled."
  exit 1
fi

exec nix run 'github:nix-community/disko/latest#disko-install' -- \
  --flake "path:$repo_root#vm" \
  --disk main "$disk"
