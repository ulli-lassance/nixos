{
  flake.modules.nixos.fish =
    { pkgs, ... }:
    {
      users.defaultUserShell = pkgs.fish;

      environment.systemPackages = with pkgs.fishPlugins; [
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

      programs.fish = {
        enable = true;

        shellAbbrs = {
          clean = "nh clean all";
          sl = "ls";
          mime = "xdg-mime query filetype";
          ping = "ping -c 5";
          open = "xdg-open";
        };

        interactiveShellInit = ''
          set fish_greeting
          builtin status get-file functions/fish_prompt.fish | source
        '';
      };
    };
}
