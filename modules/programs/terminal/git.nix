{
  flake.modules.nixos.git =
    { config, lib, ... }:
    let
      inherit (config.settings.user) gitName gitEmail;
    in
    {
      programs.git.enable = true;

      programs.lazygit.enable = true;

      hj.xdg.config.files."git/config".text = lib.generators.toGitINI {
        user = {
          name = gitName;
          email = gitEmail;
        };
        init.defaultBranch = "main";
        core.editor = "micro";

        credential."https://github.com".helper = [
          ""
          ''!f() { if [ "$1" = get ] && [ -n "$GITHUB_TOKEN" ]; then printf '%s\n' 'username=x-access-token' "password=$GITHUB_TOKEN"; fi; }; f''
        ];
      };
    };
}
