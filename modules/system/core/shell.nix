{
  flake.modules.nixos.system-shell =
    {
      config,
      pkgs,
      secretFiles,
      ...
    }:
    {
      users = {
        defaultUserShell = pkgs.fish;
      };

      sops.secrets.github_token = {
        sopsFile = secretFiles.core;
        owner = config.settings.user.username;
        mode = "0400";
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

          if test -r ${config.sops.secrets.github_token.path}
            set -gx GITHUB_TOKEN (cat ${config.sops.secrets.github_token.path})
          end
        '';
      };
    };
}
