{
  flake.modules.nixos.git =
    { config, lib, ... }:
    let
      inherit (config.settings.user) gitName gitEmail;
    in
    {
      programs.git.enable = true;

      hj.xdg.config.files."git/config" = {
        generator = lib.generators.toGitINI;
        value = {
          user = {
            name = gitName;
            email = gitEmail;
          };
          init.defaultBranch = "main";
          core.editor = "micro";
        };
      };
    };
}
