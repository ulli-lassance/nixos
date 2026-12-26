{
  flake.modules.nixos.bash = {
    programs.bash = {
      interactiveShellInit = ''
        HISTFILE="''${XDG_STATE_HOME:-$HOME/.local/state}/bash/history"
        mkdir -p -- "''${HISTFILE%/*}"
      '';

      promptInit = ''
        if [[ $TERM == dumb ]]; then
          PS1='[bash] \u@\h \w '
        else
          PS1='\[\e[33m\][bash]\[\e[0m\] \[\e[32m\]\u\[\e[0m\]@\[\e[36m\]\h\[\e[0m\] \[\e[34;1m\]\w\[\e[0m\] '
        fi

        if (( EUID )); then
          PS1+='> '
        elif [[ $TERM == dumb ]]; then
          PS1+='# '
        else
          PS1+='\[\e[31;1m\]#\[\e[0m\] '
        fi
      '';
    };
  };
}
