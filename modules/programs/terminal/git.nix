{
  flake.modules.nixos.git =
    { config, lib, ... }:
    let
      inherit (config.settings.user) name email;
    in
    {
      programs.git.enable = true;

      hj.xdg.config.files."git/config".text = lib.generators.toGitINI {
        user = { inherit name email; };
        init.defaultBranch = "main";
        core.editor = "micro";

        credential."https://github.com".helper = [
          ""
          ''!f() { if [ "$1" = get ] && [ -n "$GITHUB_TOKEN" ]; then printf '%s\n' 'username=x-access-token' "password=$GITHUB_TOKEN"; fi; }; f''
        ];
      };
    };
}
