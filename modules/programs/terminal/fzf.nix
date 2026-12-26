{
  flake.modules.nixos.fzf =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.fzf.fuzzyCompletion = true;

      # enable fzf-fish of using fish
      environment.systemPackages = lib.optional config.programs.fish.enable pkgs.fishPlugins.fzf-fish;
    };
}
