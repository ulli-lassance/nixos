{
  flake.modules.nixos.system-nix =
    {
      config,
      ...
    }:
    {
      nixpkgs.config.allowUnfree = true;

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
        flake = "${config.settings.user.home}/nixos";
        clean = {
          enable = true;
          dates = "daily";
          extraArgs = "--keep 10 --keep-since 7d";
        };
      };
    };
}
