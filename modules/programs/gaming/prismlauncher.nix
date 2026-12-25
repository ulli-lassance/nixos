{
  flake.modules.nixos.prismlauncher = { pkgs, ... }: {
    environment.systemPackages = [
      (pkgs.prismlauncher.override {
        gamemodeSupport = false;

        # Change Java runtimes available to Prism Launcher.
        jdks = [ ];

        # Add a binary required by a mod.
        additionalPrograms = [ ];
      })
    ];
  };
}
