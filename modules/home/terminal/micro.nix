{
  flake.modules.homeManager.micro =
    { ... }:
    {
      programs.micro = {
        enable = true;

        settings = {
          colorscheme = "simple";
          clipboard = "terminal";
        };
      };
    };
}
