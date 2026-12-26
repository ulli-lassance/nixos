{
  flake.modules.nixos.bat = {
    programs.bat = {
      enable = true;
      settings = {
        theme = "base16";
        style = "grid";
      };
    };

    environment.shellAliases = {
      cat = "bat";
      ccat = "command cat";
    };
  };
}
