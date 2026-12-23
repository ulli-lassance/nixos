{
  flake.modules.nixos.base =
    {
      config,
      ...
    }:
    {
      nixpkgs.config.allowUnfree = true;
      environment.sessionVariables.NIXPKGS_ALLOW_UNFREE = "1";

      nix = {
        settings = {
          auto-optimise-store = true;

          experimental-features = [
            "nix-command"
            "flakes"
          ];

          use-xdg-base-directories = true;

          trusted-users = [
            "${config.settings.user.username}"
          ];

          extra-substituters = [ ];

          extra-trusted-public-keys = [ ];
        };

        channel.enable = false;
      };

      programs.nh = {
        enable = true;
        flake = config.settings.user.flakePath;
        clean = {
          enable = true;
          extraArgs = "--keep 10 --optimise";
        };
      };
    };
}
