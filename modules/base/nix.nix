{
  flake.modules.nixos.base =
    {
      config,
      pkgs,
      ...
    }:
    {
      nixpkgs.config.allowUnfree = true;
      environment.sessionVariables.NIXPKGS_ALLOW_UNFREE = "1";

      nix = {
        package = pkgs.nixVersions.latest;
        optimise.automatic = true;
        settings = {
          auto-optimise-store = true;

          experimental-features = [
            "nix-command"
            "flakes"
          ];

          # removes ~/.nix-profile and ~/.nix-defexpr
          use-xdg-base-directories = true;

          trusted-users = [
            "@wheel"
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
          extraArgs = "--keep-since 5d --keep 5";
        };
      };
    };
}
