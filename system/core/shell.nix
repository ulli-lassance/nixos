{
  config,
  pkgs,
  ...
}:
{
  users = {
    defaultUserShell = pkgs.fish;
  };

  sops.secrets.github_token = {
    sopsFile = ./sops/secrets.yaml;
    owner = "root";
  };

  environment.variables.EDITOR = "micro";

  environment.systemPackages = with pkgs.fishPlugins; [
    fzf-fish
    autopair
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

      set -gx GITHUB_TOKEN (cat ${config.sops.secrets.github_token.path})
    '';
  };
}
