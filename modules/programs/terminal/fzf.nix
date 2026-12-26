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

      environment.variables.FZF_DEFAULT_OPTS = "--color=16";

      # Let fzf-fish configure its own keybindings.
      environment.systemPackages = lib.optional config.programs.fish.enable pkgs.fishPlugins.fzf-fish;
    };
}
