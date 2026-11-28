{ pkgs, ... }: {
  environment.systemPackages = with pkgs; [
    tree
    fd
    ripgrep
    bat
    fzf
    jq
    btop
    micro
    fastfetch
    git
  ];
}
