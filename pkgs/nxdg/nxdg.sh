set -e

fail() {
  printf 'nxdg: %s\n' "$*" >&2
  exit 1
}

usage() {
  "$coreutils/cat" <<'EOF'
Usage:
  nxdg --clean [--force]
  nxdg [--persist | --ephemeral] run [nix options] INSTALLABLE [-- ARGS...]
  nxdg [--persist | --ephemeral] shell [nix options] [INSTALLABLES...] [-c COMMAND ARGS...]

run executes the Nix app with a redirected HOME and XDG directories.
shell starts your usual shell with wrappers for the requested packages.
Only commands launched through those wrappers get the redirected home.

The working directory and filesystem access are unchanged.
    --clean       Confirm before deleting the shared application home.
    --force       Skip confirmation with --clean.
-e, --ephemeral   Use a fresh home and wait for descendants before cleanup.
-p, --persist     Reuse a shared application home.
EOF
}

persistentRoot() {
  case $xdgDirectory in
    /*) xdgRoot=$xdgDirectory ;;
    *) xdgRoot=$1/$xdgDirectory ;;
  esac
}

cleanHome() {
  persistentRoot "${HOME:?HOME is not set}"
  local home target
  while [[ $xdgRoot == */ && $xdgRoot != / ]]; do xdgRoot=${xdgRoot%/}; done
  [[ ! -L $xdgRoot ]] || fail "refusing to clean a symlink: $xdgRoot"
  [[ -e $xdgRoot ]] || return 0
  [[ -d $xdgRoot ]] || fail "not a directory: $xdgRoot"
  home=$("$coreutils/realpath" -e -- "$HOME")
  target=$("$coreutils/realpath" -e -- "$xdgRoot")
  if [[ $target == / || $home == "$target" || $home == "$target/"* ]]; then
    fail "refusing to clean $target"
  fi
  if [[ ${1:-} != --force ]]; then
    local size answer
    size=$("$coreutils/du" -sxB1 -- "$target")
    size=$("$coreutils/numfmt" --to=iec-i --suffix=B --format='%f' "${size%%$'\t'*}")
    printf 'Remove %s (%s)?\nThis will permanently delete all application data. [y/N] ' "$target" "$size" >&2
    if ! read -r answer || [[ ${answer,,} != y && ${answer,,} != yes ]]; then
      printf 'Cancelled.\n' >&2
      return 0
    fi
  fi
  "$coreutils/rm" -rf --one-file-system --preserve-root=all -- "$xdgRoot"
}

# Seed a private copy so an app cannot change the host's directory mappings.
seedUserDirs() {
  local source=$1/user-dirs.dirs target=$2/user-dirs.dirs home=$3 line
  [[ -f $source && -r $source && ! -e $target ]] || return 0
  # Expand only the standard literal $HOME prefix, never source the file.
  home=${home//\\/\\\\}
  home=${home//\"/\\\"}
  home=${home//\$/\\\$}
  home=${home//\`/\\\`}
  local tmp
  tmp=$("$coreutils/mktemp" "$2/.user-dirs.XXXXXXXX")
  while IFS= read -r line || [[ -n $line ]]; do
    if [[ $line == XDG_*_DIR=\"\$HOME/* ]]; then
      line=${line/\$HOME/"$home"}
    fi
    printf '%s\n' "$line"
  done < "$source" > "$tmp"
  "$coreutils/mv" -nT -- "$tmp" "$target"
  "$coreutils/rm" -f -- "$tmp"
}

withXdg() {
  local mode=$1 hostHome=$2 hostConfig=$3 action=$4
  shift 4
  if [[ $mode == persistent ]]; then
    persistentRoot "$hostHome"
  else
    local tempDir
    tempDir=$("$coreutils/realpath" -e -- "${TMPDIR:-/tmp}")
    xdgRoot=$("$coreutils/mktemp" -d "$tempDir/nxdg-xdg.XXXXXXXX")
    trap '"$coreutils/rm" -rf -- "$xdgRoot"' EXIT
  fi

  local -a vars=(
    "HOME=$xdgRoot"
    "XDG_CONFIG_HOME=$xdgRoot/.config"
    "XDG_DATA_HOME=$xdgRoot/.local/share"
    "XDG_CACHE_HOME=$xdgRoot/.cache"
    "XDG_STATE_HOME=$xdgRoot/.local/state"
  )
  (umask 077; "$coreutils/mkdir" -p -- "${vars[@]#*=}")
  seedUserDirs "$hostConfig" "$xdgRoot/.config" "$hostHome"

  if [[ $action == run ]]; then
    # Nix keeps its own config, registries and caches, even with --ignore-env.
    local var
    local -a flags=()
    for var in "${vars[@]}"; do
      flags+=(--set-env-var "${var%%=*}" "${var#*=}")
    done
    set -- "$nix" run "${flags[@]}" "$@"
  else
    export "${vars[@]}"
  fi
  if [[ $mode == persistent ]]; then
    exec "$@"
  fi
  "$waitTree" "$@"
}

writeLauncher() {
  local destination=$1
  shift
  {
    printf '#!%s\nexec' "$bash"
    printf ' %q' "$self" "$@"
    printf ' "$@"\n'
  } > "$destination"
  "$coreutils/chmod" +x -- "$destination"
}

shellSession() {
  local session=$1 mode=$2 hostShell=$3 hostHome=$4 hostConfig=$5
  shift 5
  local path=$PATH packagePath='' marker=$session/host-path
  local bin exe wrapper output
  local -a paths
  local -A rooted=()
  IFS=: read -r -a paths <<< "$path"
  shopt -s nullglob dotglob

  # Nix prepends the selected bin directories ahead of this marker.
  # A pre-existing store entry in the host PATH must not become a wrapper.
  for bin in "${paths[@]}"; do
    [[ $bin != "$marker" ]] || break
    [[ $bin == /nix/store/*/* && -d $bin ]] || continue
    packagePath+="${packagePath:+:}$bin"
    output=${bin#/nix/store/}
    output=/nix/store/${output%%/*}
    if [[ ! ${rooted[$output]+yes} ]]; then
      # nix shell execs its command. Keep the tools alive for the whole session.
      "$nixStore" --realise "$output" --add-root "$session/roots/${output##*/}" >/dev/null
      rooted[$output]=1
    fi
  done

  IFS=: read -r -a paths <<< "$packagePath"
  for bin in "${paths[@]}"; do
    for exe in "$bin"/*; do
      [[ -f $exe && -x $exe ]] || continue
      wrapper=$session/bin/${exe##*/}
      [[ ! -e $wrapper ]] || continue
      writeLauncher "$wrapper" _exec "$packagePath" "$mode" "$hostHome" "$hostConfig" exec "$exe"
    done
  done

  # The marker may be absent after nix shell --ignore-env.
  case $path in
    *"$marker:"*) path=${path#*"$marker:"} ;;
    *) path= ;;
  esac
  export PATH="$session/bin${path:+:$path}" SHELL="$hostShell"
  if (($# == 0)); then
    set -- "$hostShell"
  fi
  exec "$@"
}

startShell() {
  local mode=$1
  shift
  local hostShell=${SHELL:-bash}
  local -a nixArgs=() command=()

  while (($#)); do
    case $1 in
      -c|--command)
        shift
        (($#)) || fail "--command requires a command"
        command=("$@")
        break
        ;;
      --)
        nixArgs+=("$@")
        break
        ;;
      *) nixArgs+=("$1") ;;
    esac
    shift
  done

  local tempDir
  tempDir=$("$coreutils/realpath" -e -- "${TMPDIR:-/tmp}")
  session=$("$coreutils/mktemp" -d "$tempDir/nxdg.XXXXXXXX")
  trap '"$coreutils/rm" -rf -- "$session"' EXIT
  "$coreutils/mkdir" -- "$session/bin" "$session/roots"
  writeLauncher "$session/launch" _shell "$session" "$mode" "$hostShell" \
    "${HOME:?HOME is not set}" "${XDG_CONFIG_HOME:-$HOME/.config}"

  # Let Nix handle installables and flags. Its default command is $SHELL.
  if ((${#command[@]})); then
    nixArgs+=(--command "$session/launch" "${command[@]}")
  fi
  SHELL="$session/launch" PATH="$session/host-path:$PATH" "$nix" shell "${nixArgs[@]}"
}

self=$("$coreutils/realpath" -- "$0")
if [[ ${1:-} == --clean ]]; then
  [[ $# == 1 || ( $# == 2 && $2 == --force ) ]] || fail "usage: nxdg --clean [--force]"
  cleanHome "${2:-}"
  exit
fi
mode=$defaultMode
while (($#)); do
  case $1 in
    -p|--persist) mode=persistent ;;
    -e|--ephemeral) mode=ephemeral ;;
    -h|--help) usage; exit ;;
    *) break ;;
  esac
  shift
done

case ${1:-} in
  run)
    shift
    case ${1:-} in
      -h|--help) exec "$nix" run --help ;;
      --version) exec "$nix" run --version ;;
    esac
    withXdg "$mode" "${HOME:?HOME is not set}" "${XDG_CONFIG_HOME:-$HOME/.config}" run "$@"
    ;;
  shell)
    shift
    case ${1:-} in
      -h|--help) exec "$nix" shell --help ;;
      --version) exec "$nix" shell --version ;;
    esac
    startShell "$mode" "$@"
    ;;
  _shell) shift; shellSession "$@" ;;
  _exec)
    export PATH="$2:$PATH"
    shift 2
    withXdg "$@"
    ;;
  "") usage ;;
  *) fail "unknown command '$1' (see nxdg --help)" ;;
esac
