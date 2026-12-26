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
        sponge

        # wait for v2.1 to test again
        (autopair.overrideAttrs (old: {
          version = "1.0.4";

          src = pkgs.fetchFromGitHub {
            owner = "jorgebucaran";
            repo = "autopair.fish";
            rev = "1.0.4";
            hash = "sha256-s1o188TlwpUQEN3X5MxUlD/2CFCpEkWu83U9O+wg3VU=";
          };
        }))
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
