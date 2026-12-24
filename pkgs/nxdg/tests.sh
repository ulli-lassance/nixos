#!/usr/bin/env bash
# Usage: bash tests.sh /path/to/bin/nxdg /nix/store/...-bash [relative-home]
# The fixture and child scripts must retain literal variable references.
# shellcheck disable=SC2016
set -euo pipefail
nxdg=$(realpath "$1")
pkg=$2
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/host home" XDG_CONFIG_HOME="$tmp/config" SHELL="$pkg/bin/bash"
export XDG_CACHE_HOME="$tmp/cache" XDG_STATE_HOME="$tmp/state" XDG_DATA_HOME="$tmp/data"
export TMPDIR="$tmp"
root=$HOME/${3:-.local/share/nxdg}
mkdir -p "$HOME" "$XDG_CONFIG_HOME" "$tmp/flake" "$tmp/work"
cd "$tmp/work"
printf '%s\n' 'XDG_DOWNLOAD_DIR="$HOME/Downloads"' > "$XDG_CONFIG_HOME/user-dirs.dirs"
cat > "$tmp/flake/flake.nix" <<EOF
{ outputs = { self }: {
  apps.$(nix eval --impure --raw --expr builtins.currentSystem).default = {
    type = "app";
    program = "$pkg/bin/bash";
  };
}; }
EOF
app=path:$tmp/flake
check='
  set -eu
  [[ $HOME == "$1" && $PWD == "$2" && $3 == "two words" ]]
  [[ $XDG_CONFIG_HOME == "$HOME/.config" && $XDG_DATA_HOME == "$HOME/.local/share" ]]
  [[ $XDG_STATE_HOME == "$HOME/.local/state" && $XDG_CACHE_HOME == "$HOME/.cache" ]]
  for dir in "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_STATE_HOME" "$XDG_CACHE_HOME"; do
    [[ -d $dir ]]
  done
  printf ok > "$HOME/.legacy"
  printf ok > "$4"
'
"$nxdg" run "$app" -- -c "$check" _ "$root" "$PWD" "two words" "$HOME/explicit"
[[ $(<"$HOME/explicit") == ok && ! -e $HOME/.legacy ]]
[[ -d $XDG_CACHE_HOME/nix && ! -e $root/.cache/nix ]]
[[ $(<"$root/.config/user-dirs.dirs") == "XDG_DOWNLOAD_DIR=\"$HOME/Downloads\"" ]]
printf custom > "$root/.config/user-dirs.dirs"
"$nxdg" run -i -k HOME "$app" -- -c "$check" _ "$root" "$PWD" "two words" "$HOME/explicit"
"$nxdg" shell -i "$pkg" -c bash -c "$check" _ "$root" "$PWD" "two words" "$HOME/explicit"
[[ $(<"$root/.config/user-dirs.dirs") == custom ]]
export expected=$root
"$nxdg" shell "$pkg" <<'EOF'
set -eu
[[ $HOME == "$TMPDIR/host home" && $XDG_CONFIG_HOME == "$TMPDIR/config" ]]
bash -c '[[ $HOME == "$expected" && $(<"$HOME/.legacy") == ok ]]'
EOF

# The launcher exits first. Its descendant must still have a writable home,
# and its exit status must not replace the launcher's.
detach='
  printf %s "$HOME" > "$1/home"
  ( "$2" 0.2; printf done > "$HOME/probe" && printf ok > "$1/result" ) \
    </dev/null >/dev/null 2>&1 &
  exit 42
'
for cmd in run shell; do
  args=(run -i "$app" --)
  if [[ $cmd == shell ]]; then args=(shell "$pkg" -c bash); fi
  status=0
  "$nxdg" -e "${args[@]}" -c "$detach" _ "$tmp" "$(type -P sleep)" || status=$?
  ephemeral=$(<"$tmp/home")
  [[ $status == 42 && $(<"$tmp/result") == ok && ! -e $ephemeral && $ephemeral != "$root" ]]
  rm "$tmp/result"
done

if "$nxdg" --clean run 2>/dev/null; then exit 1; fi
for answer in '' n nope; do
  prompt=$("$nxdg" --clean <<< "$answer" 2>&1)
  [[ $prompt == *"$root ("*"B)"*"[y/N]"* && -f $root/.legacy ]]
done
"$nxdg" --clean </dev/null
[[ -f $root/.legacy ]]
ln -s "$HOME" "$root/link"
"$nxdg" --clean <<< Y
"$nxdg" --clean </dev/null
[[ ! -e $root && -f $HOME/explicit && -f $XDG_CONFIG_HOME/user-dirs.dirs ]]
mkdir "$root"
"$nxdg" --clean --force </dev/null
[[ ! -e $root ]]
ln -s "$HOME" "$root"
if "$nxdg" --clean --force 2>/dev/null; then exit 1; fi
[[ -L $root && -f $HOME/explicit ]]
echo "Passed: $nxdg"
