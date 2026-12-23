{
  flake.modules.nixos.base =
    {
      pkgs,
      ...
    }:
    {
      users = {
        defaultUserShell = pkgs.fish;
      };

      environment.variables.EDITOR = "micro";

      environment.systemPackages = with pkgs.fishPlugins; [
        fzf-fish
        autopair
        sponge
      ];

      programs.zoxide = {
        enable = true;
        flags = [ "--cmd cd" ];
      };

      programs.fish = {
        enable = true;

        shellAliases = { };

        interactiveShellInit = ''
          set fish_greeting
        '';
      };
    };
}
