{
  flake.modules.nixos.terminal-packages =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        fd
        ripgrep
        jq
        btop
        nvtop
        killall
      ];
    };
}
