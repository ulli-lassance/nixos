{
  flake.modules.homeManager.git =
    { osConfig, ... }:
    {
      programs.git = {
        enable = true;

        settings = {
          user = {
            name = osConfig.settings.user.name;
            email = osConfig.settings.user.email;
          };

          init.defaultBranch = "main";
          core.editor = "micro";

          credential."https://github.com".helper = [
            ""
            ''!f() { if [ "$1" = get ] && [ -n "$GITHUB_TOKEN" ]; then printf '%s\n' 'username=x-access-token' "password=$GITHUB_TOKEN"; fi; }; f''
          ];
        };
      };
    };
}
