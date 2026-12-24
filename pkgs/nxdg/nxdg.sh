set -e

fail() {
  printf 'nxdg: %s\n' "$*" >&2
  exit 1
}

usage() {
  "$coreutils/cat" <<'EOF'
Usage:
  nxdg [--persist | --ephemeral] run [nix options] INSTALLABLE [-- ARGS...]
  nxdg [--persist | --ephemeral] shell [nix options] [INSTALLABLES...] [-c COMMAND ARGS...]

run executes the Nix app with redirected XDG directories.
shell starts your usual shell with wrappers for the requested packages.
Only commands launched through those wrappers get redirected XDG directories.

HOME, the working directory, and filesystem access are unchanged.
-e, --ephemeral   Give each command fresh XDG directories.
-p, --persist     Reuse persistent XDG directories.
EOF
}

withXdg() {
  local mode=$1 hostHome=$2
  shift 2
  if [[ $mode == persistent ]]; then
    case $xdgDirectory in
      /*) xdgRoot=$xdgDirectory ;;
      *) xdgRoot=$hostHome/$xdgDirectory ;;
    esac
  else
    local tempDir
    tempDir=$("$coreutils/realpath" -e -- "${TMPDIR:-/tmp}")
    xdgRoot=$("$coreutils/mktemp" -d "$tempDir/nxdg-xdg.XXXXXXXX")
    trap '"$coreutils/rm" -rf -- "$xdgRoot"' EXIT
  fi

  export XDG_CONFIG_HOME="$xdgRoot/.config"
  export XDG_DATA_HOME="$xdgRoot/.local/share"
  export XDG_CACHE_HOME="$xdgRoot/.cache"
  export XDG_STATE_HOME="$xdgRoot/.local/state"
  (umask 077; "$coreutils/mkdir" -p -- "$XDG_CONFIG_HOME" "$XDG_DATA_HOME" "$XDG_CACHE_HOME" "$XDG_STATE_HOME")
  if [[ $mode == persistent ]]; then
    exec "$@"
  fi
  "$@"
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
  local session=$1 mode=$2 hostShell=$3 hostHome=$4
  shift 4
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
      writeLauncher "$wrapper" _exec "$packagePath" "$mode" "$hostHome" "$exe"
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

  session=$("$coreutils/mktemp" -d "${TMPDIR:-/tmp}/nxdg.XXXXXXXX")
  trap '"$coreutils/rm" -rf -- "$session"' EXIT
  "$coreutils/mkdir" -- "$session/bin" "$session/roots"
  writeLauncher "$session/launch" _shell "$session" "$mode" "$hostShell" "${HOME:?HOME is not set}"

  # Let Nix handle installables and flags. Its default command is $SHELL.
  if ((${#command[@]})); then
    nixArgs+=(--command "$session/launch" "${command[@]}")
  fi
  SHELL="$session/launch" PATH="$session/host-path:$PATH" "$nix" shell "${nixArgs[@]}"
}

self=$("$coreutils/realpath" -- "$0")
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
    withXdg "$mode" "${HOME:?HOME is not set}" "$nix" run "$@"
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
